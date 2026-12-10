// Recordatorio diario con Web Push. Es de la cuenta, no del idioma: mientras ese día no se haya estudiado en
// ningún idioma, el servidor avisa hasta 3 veces (9, 15 y 20 h locales; nunca antes de 7 ni después de 22).
// El texto lo pone el service worker (public/sw-push.js). Se activa por dispositivo (cada navegador o teléfono).
import { ref } from 'vue'
import { pushApi } from '../../api/apiClient.js'

const KEY = 'tl:reminder'   // { on } de este dispositivo; la verdad la tiene la suscripción (syncReminder)

export const reminder = ref(read())

function read() {
    try {
        return { on: !!JSON.parse(localStorage.getItem(KEY) || 'null')?.on }
    } catch {
        return { on: false }
    }
}

function save(v) {
    reminder.value = v
    try { localStorage.setItem(KEY, JSON.stringify(v)) } catch { /* modo privado */ }
}

/** iPhone/iPad solo permiten avisos si la app está instalada en la pantalla de inicio. */
export function isIos() {
    return /iphone|ipad|ipod/i.test(navigator.userAgent) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1)
}

export function isStandalone() {
    return window.matchMedia?.('(display-mode: standalone)').matches || navigator.standalone === true
}

/** 'ok' | 'unsupported' | 'ios-install' (iPhone sin instalar) | 'denied' (permiso bloqueado) */
export function support() {
    if (typeof window === 'undefined' || !('serviceWorker' in navigator) || !('Notification' in window)) {
        return isIos() && !isStandalone() ? 'ios-install' : 'unsupported'
    }
    if (!('PushManager' in window)) return isIos() && !isStandalone() ? 'ios-install' : 'unsupported'
    if (Notification.permission === 'denied') return 'denied'
    return 'ok'
}

let serverKey = null
/** Llave del servidor; null si el servidor no tiene recordatorios configurados. */
export async function serverEnabled() {
    if (serverKey === null) {
        try {
            const r = await pushApi.key()
            serverKey = r?.enabled && r.publicKey ? r.publicKey : ''
        } catch {
            return false   // sin conexión: no se guarda, se reintenta luego
        }
    }
    return !!serverKey
}

function keyBytes(b64) {
    const pad = '='.repeat((4 - (b64.length % 4)) % 4)
    const raw = atob((b64 + pad).replace(/-/g, '+').replace(/_/g, '/'))
    return Uint8Array.from(raw, (c) => c.charCodeAt(0))
}

async function registration() {
    const reg = await Promise.race([
        navigator.serviceWorker.ready,
        new Promise((_, rej) => setTimeout(() => rej(new Error('sw')), 8000)),
    ])
    return reg
}

function zone() {
    try { return Intl.DateTimeFormat().resolvedOptions().timeZone } catch { return 'America/Mexico_City' }
}

const wait = (ms) => new Promise((r) => setTimeout(r, ms))

/**
 * Suscripción del navegador. Si falla ("Registration failed - push service error": el servicio de avisos del
 * teléfono no respondió, o quedó una suscripción vieja de otra llave), borra la que haya y reintenta 2 veces.
 */
async function subscribe(reg) {
    const opts = { userVisibleOnly: true, applicationServerKey: keyBytes(serverKey) }
    let last
    for (let i = 0; i < 3; i++) {
        try {
            const current = await reg.pushManager.getSubscription()
            if (current && i === 0) return current
            if (current) await current.unsubscribe().catch(() => {})
            return await reg.pushManager.subscribe(opts)
        } catch (e) {
            last = e
            await wait(1500 * (i + 1))
        }
    }
    console.warn('[push] subscribe', last)
    const err = new Error(
        'El servicio de notificaciones del teléfono no respondió. Intenta en unos minutos; si sigue, revisa que '
        + 'Chrome tenga permiso de notificaciones y que Servicios de Google Play esté actualizado.',
    )
    // Detalle técnico del navegador (p. ej. «AbortError: Registration failed - push service error»), para diagnosticar
    err.detail = [last?.name, last?.message].filter(Boolean).join(': ')
    throw err
}

/** Activa el recordatorio en este dispositivo. Pide permiso si hace falta. Lanza Error con mensaje para la interfaz. */
export async function enable() {
    if (!(await serverEnabled())) throw new Error('Los recordatorios no están disponibles por ahora.')
    const perm = Notification.permission === 'granted' ? 'granted' : await Notification.requestPermission()
    if (perm !== 'granted') throw new Error('Necesitamos tu permiso para mandarte notificaciones. Revísalo en los ajustes del navegador.')
    let reg
    try { reg = await registration() } catch { throw new Error('Recarga la app e intenta de nuevo.') }
    const sub = await subscribe(reg)
    const json = sub.toJSON()
    await pushApi.subscribe({ endpoint: json.endpoint, keys: json.keys, timeZone: zone() })
    save({ on: true })
}

export async function disable() {
    save({ on: false })
    try {
        const reg = await registration()
        const sub = await reg.pushManager.getSubscription()
        if (sub) {
            await pushApi.unsubscribe(sub.endpoint).catch(() => {})
            await sub.unsubscribe()
        }
    } catch { /* sin service worker: no hay nada que quitar */ }
}

export async function sendTest() {
    const reg = await registration()
    const sub = await reg.pushManager.getSubscription()
    if (!sub) throw new Error('Activa el recordatorio primero.')
    const r = await pushApi.test(sub.endpoint)
    if (!r?.sent) throw new Error('No se pudo enviar. Intenta desactivar y activar el recordatorio.')
}

/** Al cerrar sesión: este dispositivo deja de recibir avisos de esa cuenta (el servidor la borra al primer 410). */
export function forgetDevice() {
    if (!reminder.value.on) return
    save({ on: false })
    if (typeof navigator === 'undefined' || !navigator.serviceWorker) return
    navigator.serviceWorker.getRegistration()
        .then((reg) => reg?.pushManager.getSubscription())
        .then((sub) => sub?.unsubscribe())
        .catch(() => {})
}

/**
 * Estado real de este dispositivo: hay suscripción en el navegador, permiso concedido y el servidor la tiene
 * con esta cuenta. Corrige lo guardado si no coincide (p. ej. se quitó el permiso o se activó con otra cuenta).
 */
export async function syncReminder() {
    try {
        if (support() !== 'ok' || Notification.permission !== 'granted') { save({ on: false }); return false }
        const reg = await registration()
        const sub = await reg.pushManager.getSubscription()
        if (!sub) { save({ on: false }); return false }
        const r = await pushApi.status(sub.endpoint)
        save({ on: !!r?.subscribed })
        return !!r?.subscribed
    } catch {
        return reminder.value.on   // sin conexión: se deja como estaba
    }
}

// ─────────────────────────────────────────────
// Invitación al entrar (NotificationsPrompt.vue): una vez por cuenta y dispositivo, después de la
// bienvenida y antes del aviso de verificar correo. decided=false detiene ese aviso mientras se decide.
// ─────────────────────────────────────────────
export const pushPrompt = ref({ decided: false, open: false })

const promptKey = (userId) => `tl:push-prompted:${userId}`

export function wasPrompted(userId) {
    try { return localStorage.getItem(promptKey(userId)) === '1' } catch { return true }
}

export function markPrompted(userId) {
    try { localStorage.setItem(promptKey(userId), '1') } catch { /* sin almacenamiento */ }
}
