// Marco e insignia de apoyo de cada avatar (components/ui/UserAvatar.vue).
// Las listas piden varios nombres a la vez: se juntan durante un momento y se hace una sola llamada (/api/marcos/de).
import { reactive } from 'vue'
import { framesApi, hasSession } from '../../api/apiClient.js'

const cache = reactive({})        // nombre en minúsculas → { frame, plan, badges }
const asked = new Set()
let pending = new Set()
let timer = null
const WAIT_MS = 40
const CHUNK = 60

const key = (name) => String(name || '').trim().toLowerCase()

/** { frame, plan, badges } del usuario (reactivo); la primera vez lo pide al servidor. null mientras no llega. */
export function frameOf(name) {
    const k = key(name)
    if (!k) return null
    if (!(k in cache) && !asked.has(k) && hasSession()) {
        asked.add(k)
        pending.add(k)
        clearTimeout(timer)
        timer = setTimeout(flush, WAIT_MS)
    }
    return cache[k] ?? null
}

async function flush() {
    const names = [...pending]
    pending = new Set()
    for (let i = 0; i < names.length; i += CHUNK) {
        const part = names.slice(i, i + CHUNK)
        try {
            const res = (await framesApi.of(part)) || {}
            part.forEach((n) => { cache[n] = res[n] || { frame: null, plan: 'free', badges: [] } })
        } catch {
            part.forEach((n) => asked.delete(n))   // sin conexión: se vuelve a intentar la próxima vez
        }
    }
}

/** Después de elegir marco (o cambiar de plan) se actualiza sin esperar al servidor. */
export function rememberFrame(name, info) {
    const k = key(name)
    if (k) cache[k] = { ...(cache[k] || { plan: 'free' }), ...info }
}

/** Al cerrar sesión. */
export function forgetFrames() {
    Object.keys(cache).forEach((k) => delete cache[k])
    asked.clear()
}
