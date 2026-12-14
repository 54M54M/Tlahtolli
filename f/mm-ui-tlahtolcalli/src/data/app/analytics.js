// Analítica sin cookies con GoatCounter (https://www.goatcounter.com): solo cuenta visitas por página,
// sin cookies, sin guardar IP ni identificar personas. Ver /privacidad.
//
// Se activa con VITE_GOATCOUNTER_URL en Netlify.
// Sin esa variable, en el sitio de desarrollo o en localhost no se carga nada.
import { IS_DEV_SITE } from '../../api/apiClient.js'

const ENDPOINT = import.meta.env.VITE_GOATCOUNTER_URL || ''
let ready = null

function enabled() {
    if (!ENDPOINT || IS_DEV_SITE || typeof window === 'undefined') return false
    const host = window.location.hostname
    return host !== 'localhost' && host !== '127.0.0.1'
}

function load() {
    if (ready) return ready
    ready = new Promise(resolve => {
        // La página cuenta a mano en cada cambio de ruta (es una SPA)
        window.goatcounter = { no_onload: true }
        const s = document.createElement('script')
        s.async = true
        s.src = 'https://gc.zgo.at/count.js'
        s.dataset.goatcounter = ENDPOINT
        s.onload = () => resolve(true)
        s.onerror = () => resolve(false)
        document.head.appendChild(s)
    })
    return ready
}

/**
 * Ruta a contar sin datos de la persona: en /app se usa el patrón de la ruta (/app/leccion/:unitId),
 * no la URL real, para no mandar ids de unidades ni de usuarios.
 */
function pathOf(to) {
    if (!to.path.startsWith('/app')) return to.path
    const pattern = to.matched.at(-1)?.path
    return pattern || '/app'
}

/** Llamar una vez con el router (main.js). */
export function setupAnalytics(router) {
    if (!enabled()) return
    router.afterEach(async (to, from, failure) => {
        if (failure) return
        if (!(await load())) return
        window.goatcounter?.count?.({ path: pathOf(to), title: to.name ? String(to.name) : '' })
    })
}

/** Evento sin datos de la persona (p. ej. 'leccion-terminada'). Solo si la analítica está activa. */
export async function countEvent(name) {
    if (!enabled() || !name) return
    if (!(await load())) return
    window.goatcounter?.count?.({ path: `evento/${name}`, title: name, event: true })
}
