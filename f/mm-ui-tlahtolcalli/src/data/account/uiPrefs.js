// src/data/account/uiPrefs.js
// Preferencias de la interfaz guardadas en este dispositivo (Perfil → Ajustes → Preferencias).
//   duoButtons: opciones, fichas y botones de acción con relieve (clase "tl-duo" en <html>, src/style.css).
//   animationsOn: animaciones y transiciones; apagadas, clase "tl-no-anim" en <html> (src/style.css).
//   motivationOn: mensajes de ánimo en lecciones («¡Que buen ojo!», «¡Imparable!»); apagados, textos neutros.
//   streakScreenOn: pantalla de la racha al terminar una lección.

import { ref, watch } from 'vue'

const KEY_DUO = 'tl-pref-duo-buttons'
const KEY_ANIM = 'tl-pref-animations'
const KEY_MOTIVATION = 'tl-pref-motivation'
const KEY_STREAK_SCREEN = 'tl-pref-streak-screen'

function read(key, fallback) {
    try {
        const v = localStorage.getItem(key)
        return v === null ? fallback : v === '1'
    } catch {
        return fallback
    }
}

const browser = typeof window !== 'undefined'
export const duoButtons = ref(browser ? read(KEY_DUO, true) : true)
export const animationsOn = ref(browser ? read(KEY_ANIM, true) : true)
export const motivationOn = ref(browser ? read(KEY_MOTIVATION, true) : true)
export const streakScreenOn = ref(browser ? read(KEY_STREAK_SCREEN, true) : true)

function apply() {
    if (typeof document === 'undefined') return
    document.documentElement.classList.toggle('tl-duo', !!duoButtons.value)
    document.documentElement.classList.toggle('tl-no-anim', !animationsOn.value)
}

function persist(key, r, withApply = false) {
    watch(r, on => {
        if (withApply) apply()
        try { localStorage.setItem(key, on ? '1' : '0') } catch { /* sin almacenamiento */ }
    })
}

/** Sin animaciones: la apagó la persona o el sistema pide reducir movimiento. */
export function reduceMotion() {
    return !animationsOn.value || !!(browser && window.matchMedia?.('(prefers-reduced-motion: reduce)').matches)
}

/** Llamar una vez al iniciar la app (main.js). */
export function setupUiPrefs() {
    apply()
    persist(KEY_DUO, duoButtons, true)
    persist(KEY_ANIM, animationsOn, true)
    persist(KEY_MOTIVATION, motivationOn)
    persist(KEY_STREAK_SCREEN, streakScreenOn)
}

/**
 * Teclado del teléfono: deja en --tl-kb (en <html>) cuánto tapa la pantalla, para subir la barra de
 * Verificar (.tl-kb en src/style.css). En Chrome Android con interactive-widget=resizes-content (index.html)
 * la pantalla ya se encoge y aquí da 0; sirve para iOS y Chrome viejos.
 */
export function setupKeyboardInset() {
    if (typeof window === 'undefined' || !window.visualViewport) return
    const vv = window.visualViewport
    const root = document.documentElement
    const update = () => {
        const covered = Math.round(window.innerHeight - vv.height - vv.offsetTop)
        root.style.setProperty('--tl-kb', covered > 80 ? `${covered}px` : '0px')
    }
    vv.addEventListener('resize', update)
    vv.addEventListener('scroll', update)
    update()
}
