// Primero el idioma: los módulos que arman textos al cargar ya lo leen
import { i18n } from './i18n/index.js'
import { createApp, watch } from 'vue'
import { createPinia } from 'pinia'
import piniaPluginPersistedstate from 'pinia-plugin-persistedstate'
import './style.css'
import App from './App.vue'
import router from './router'
import { warmUpBackend, configureAuth } from './api/apiClient.js'
import { useAuthStore } from './stores/auth.js'
import { palettePlugin } from './utils/palette.js'
import { setupPWA } from './pwa.js'
import { setupOfflineSync } from './offline/sync.js'
import { setupUiPrefs, setupKeyboardInset } from './data/account/uiPrefs.js'
import { setupFeedback } from './data/app/feedback.js'
import { setupAnalytics } from './data/app/analytics.js'
import { startNotice, stopNotice } from './data/social/socialNotice.js'
import { tellServiceWorker } from './i18n/accountLang.js'
import { setupMonitoring } from './data/app/monitoring.js'

// Despertar el backend antes de que el usuario haga login
warmUpBackend()

const pinia = createPinia()
pinia.use(piniaPluginPersistedstate)

// Visitas por página sin cookies (solo si VITE_GOATCOUNTER_URL está definida; antes del router para contar la primera)
setupAnalytics(router)

const app = createApp(App)

app
    .use(i18n)
    .use(pinia)
    .use(palettePlugin)
    .use(router)

// Cada petición lleva el token; si el backend responde 401, se cierra la sesión
const authStore = useAuthStore()
configureAuth({
    token: () => authStore.token,
    unauthorized: () => {
        if (!authStore.user) return
        authStore.logout({ keepReminder: true })   // se cerró sola: el recordatorio sigue
        router.push('/login')
    },
})

// Puntito rojo de Amigos (solicitudes y seguidores nuevos): solo con sesión
watch(() => authStore.token, (t) => { if (t) startNotice(); else stopNotice() }, { immediate: true })

// Se monta cuando el router resolvió la primera ruta: así el HTML prerenderizado
// (portada, cómo se usa, novedades, privacidad, términos) se reemplaza sin parpadeo en blanco
router.isReady().then(() => app.mount('#app'))

// Errores del front en Sentry (solo con VITE_SENTRY_DSN; src/data/app/monitoring.js)
setupMonitoring(app, router)

// Sin conexión: detecta cuándo se va y vuelve el internet y envía lo que se hizo mientras (src/offline)
setupOfflineSync()

// Preferencias de la interfaz (diseño de opciones y fichas)
setupUiPrefs()
setupFeedback()
setupKeyboardInset()

// Service worker: la app abre al instante, funciona instalada y avisa cuando hay versión nueva
setupPWA()
// El recordatorio diario sale en el idioma de la app
tellServiceWorker()

// Al tocar un aviso de seguidores con la app abierta: lleva a Amigos, salvo a media lección
const BUSY_ROUTES = ['Leccion', 'NivelRapido', 'Bienvenida']
if (typeof navigator !== 'undefined' && 'serviceWorker' in navigator) {
    navigator.serviceWorker.addEventListener('message', (e) => {
        const d = e.data
        if (!d || d.type !== 'tl:open' || typeof d.url !== 'string' || !d.url.startsWith('/app')) return
        if (BUSY_ROUTES.includes(router.currentRoute.value.name)) return
        router.push(d.url).catch(() => {})
    })
}
