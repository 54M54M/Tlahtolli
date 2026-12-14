// Errores del front en Sentry (plan gratis): solo se activa con VITE_SENTRY_DSN en Netlify.
// Sin datos personales: no manda IP ni correo, ni el contenido de lo que la persona escribe. Ver /privacidad.
// Se carga aparte (import dinámico) para no hacer más pesada la app.
import { IS_DEV_SITE } from '../../api/apiClient.js'
import { APP_VERSION, APP_COMMIT } from '../../version.js'

const DSN = import.meta.env.VITE_SENTRY_DSN || ''

function enabled() {
    if (!DSN || typeof window === 'undefined') return false
    const host = window.location.hostname
    return host !== 'localhost' && host !== '127.0.0.1'
}

/** Errores que no son fallas de la app (sin conexión, la persona canceló, extensiones del navegador). */
export function ignorable(event, hint) {
    const err = hint?.originalException
    if (err?.offline) return true
    const msg = String(err?.message || event?.message || '')
    return /Failed to fetch|NetworkError|Load failed|AbortError|ResizeObserver loop/i.test(msg)
}

/** Quita lo que pueda identificar a la persona (usuario, ruta con nombre, textos escritos). */
export function scrub(event) {
    if (!event) return event
    delete event.user
    if (event.request) {
        delete event.request.cookies
        if (event.request.url) event.request.url = event.request.url.replace(/\/app\/u\/[^/?#]+/, '/app/u/:usuario')
    }
    return event
}

/** Llamar una vez con la app y el router (main.js). */
export async function setupMonitoring(app, router) {
    if (!enabled()) return
    try {
        const Sentry = await import('@sentry/vue')
        Sentry.init({
            app,
            dsn: DSN,
            environment: IS_DEV_SITE ? 'dev' : 'production',
            release: APP_COMMIT ? `${APP_VERSION}+${APP_COMMIT}` : APP_VERSION,
            sendDefaultPii: false,
            tracesSampleRate: 0,
            integrations: [],
            beforeSend: (event, hint) => (ignorable(event, hint) ? null : scrub(event)),
        })
        router.afterEach((to) => Sentry.setTag('route', String(to.name || 'sin-nombre')))
    } catch (e) {
        console.warn('[monitoring] no se pudo iniciar Sentry:', e?.message)
    }
}
