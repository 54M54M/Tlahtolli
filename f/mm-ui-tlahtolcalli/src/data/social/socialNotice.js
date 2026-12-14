// Puntito rojo de Novedades: solicitudes para seguirte, seguidores nuevos, invitaciones a racha y choques de mano
// desde la última vez que abriste Novedades (o la pestaña Amigos del perfil).
//  · En la barra de navegación sale junto a «Novedades» (dentro de la vista ya no se muestra).
//  · Al abrir Novedades se marca como visto (POST /profiles/me/notice/seen) y desaparece.
import { computed, ref } from 'vue'
import { profilesApi } from '../../api/apiClient.js'

const EVERY_MS = 5 * 60 * 1000

export const notice = ref({ requests: 0, newFollowers: 0, invites: 0, highFives: 0, total: 0 })
export const hasNotice = computed(() => (notice.value?.total || 0) > 0)

let timer = null
let busy = false

export async function refreshNotice() {
    if (busy) return
    busy = true
    try {
        const n = await profilesApi.notice()
        if (n) notice.value = n
    } catch { /* sin conexión o sin sesión: se queda como estaba */ } finally {
        busy = false
    }
}

/** Al abrir la pestaña Amigos. */
export async function markNoticeSeen() {
    if (!hasNotice.value) return
    notice.value = { requests: 0, newFollowers: 0, invites: 0, highFives: 0, total: 0 }
    try { await profilesApi.noticeSeen() } catch { /* se reintenta la próxima vez */ }
}

/** Revisa al iniciar, cada 5 min con la app a la vista y al volver a ella. */
export function startNotice() {
    if (timer || typeof window === 'undefined') return
    refreshNotice()
    timer = setInterval(() => { if (document.visibilityState === 'visible') refreshNotice() }, EVERY_MS)
    document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'visible') refreshNotice() })
}

export function stopNotice() {
    clearInterval(timer)
    timer = null
    notice.value = { requests: 0, newFollowers: 0, invites: 0, highFives: 0, total: 0 }
}
