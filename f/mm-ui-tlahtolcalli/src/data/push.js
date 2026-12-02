// Recordatorio diario con Web Push. El servidor guarda a dónde mandar el aviso y la hora local;
// el texto lo pone el service worker (public/sw-push.js). Funciona por dispositivo.
import { ref } from 'vue'
import { pushApi } from '../api/apiClient.js'

const KEY = 'tl:reminder'   // { on, at } de este dispositivo

export const reminder = ref(read())

function read() {
    try {
        const v = JSON.parse(localStorage.getItem(KEY) || 'null')
        return { on: !!v?.on, at: /^\d{2}:\d{2}$/.test(v?.at) ? v.at : '19:00' }
    } catch {
        return { on: false, at: '19:00' }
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

/** Activa o cambia la hora. Pide permiso si hace falta. Lanza Error con mensaje para la interfaz. */
export async function enable(at = reminder.value.at) {
    if (!(await serverEnabled())) throw new Error('Los recordatorios no están disponibles por ahora.')
    const perm = Notification.permission === 'granted' ? 'granted' : await Notification.requestPermission()
    if (perm !== 'granted') throw new Error('Necesitamos tu permiso para mandarte notificaciones. Revísalo en los ajustes del navegador.')
    let reg
    try { reg = await registration() } catch { throw new Error('Recarga la app e intenta de nuevo.') }
    let sub = await reg.pushManager.getSubscription()
    if (!sub) sub = await reg.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: keyBytes(serverKey) })
    const json = sub.toJSON()
    await pushApi.subscribe({ endpoint: json.endpoint, keys: json.keys, remindAt: at, timeZone: zone() })
    save({ on: true, at })
}

export async function disable() {
    save({ ...reminder.value, on: false })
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
    save({ ...reminder.value, on: false })
    if (typeof navigator === 'undefined' || !navigator.serviceWorker) return
    navigator.serviceWorker.getRegistration()
        .then((reg) => reg?.pushManager.getSubscription())
        .then((sub) => sub?.unsubscribe())
        .catch(() => {})
}
