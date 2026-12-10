// src/pwa.js
// Registro del service worker (solo en el navegador; lo llama main.js).
// Cuando hay una versión nueva, avisa con el evento 'tl:update-ready' y UpdatePrompt.vue
// le pregunta al usuario. applyUpdate() activa la versión nueva y recarga.
// checkForUpdates(): botón «Buscar actualizaciones» (Perfil); si hay versión nueva la aplica sin preguntar.
import { registerSW } from 'virtual:pwa-register'

let update = null
let ready = false

export function setupPWA() {
    if (typeof window === 'undefined' || !('serviceWorker' in navigator)) return
    update = registerSW({
        immediate: true,
        onNeedRefresh() {
            ready = true
            window.dispatchEvent(new CustomEvent('tl:update-ready'))
        },
        onRegisteredSW(_url, registration) {
            // Revisa si hay versión nueva cada hora (la app instalada puede quedarse abierta días)
            if (registration) setInterval(() => registration.update().catch(() => {}), 60 * 60 * 1000)
        },
        onRegisterError(err) {
            console.warn('[pwa] no se pudo registrar el service worker:', err)
        },
    })
}

export const updateReady = () => ready

export function applyUpdate() {
    if (update) update(true)
    else window.location.reload()
}

/**
 * Busca una versión nueva en el momento. Si la hay, la activa y recarga (sin preguntar).
 * Devuelve 'updating' | 'latest' (ya es la más reciente) | 'offline' (sin conexión) | 'unsupported'.
 */
export async function checkForUpdates(timeoutMs = 15000) {
    if (typeof window === 'undefined' || !('serviceWorker' in navigator)) return 'unsupported'
    if (ready) { applyUpdate(); return 'updating' }
    const reg = await navigator.serviceWorker.getRegistration()
    if (!reg) return 'unsupported'

    // onNeedRefresh avisa cuando la versión nueva terminó de descargarse
    let stop
    const found = new Promise((resolve) => {
        const on = () => resolve(true)
        window.addEventListener('tl:update-ready', on, { once: true })
        const t = setTimeout(() => resolve(false), timeoutMs)
        stop = () => { clearTimeout(t); window.removeEventListener('tl:update-ready', on) }
    })
    try {
        await reg.update()
    } catch {
        stop()
        return navigator.onLine === false ? 'offline' : 'latest'
    }
    if (!reg.installing && !reg.waiting) { stop(); return 'latest' }
    const ok = reg.waiting ? true : await found
    stop()
    if (!ok) return 'latest'
    ready = true
    applyUpdate()
    return 'updating'
}
