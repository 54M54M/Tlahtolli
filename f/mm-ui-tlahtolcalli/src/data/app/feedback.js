// src/data/app/feedback.js
// Sonidos y vibración de la app (Perfil → Ajustes → Preferencias). Se guardan en este dispositivo.
//   success: respuesta correcta · fail: respuesta incorrecta · tap: tocar una opción o ficha (.tl-choice)
//   pair / miss: par correcto / par equivocado (Selecciona los pares) · complete: lección o nivel terminado
//   card: «pok» al tocar la tarjeta de un nivel o unidad · locked: tarjeta bloqueada
//   advance: versión corta del arpegio final (CONTINUAR al siguiente nivel)
//   claim: «tok» del botón Recibir EXP · fire: se enciende la racha (fogonazo y chisporroteo)
//   En el HTML, data-tl-sound="card|locked" en un elemento hace que suene al tocarlo.
// Los sonidos se generan con Web Audio (sin archivos que descargar ni licencias). La vibración usa
// navigator.vibrate: funciona en Android; iPhone (Safari) no la permite y simplemente no vibra.

import { ref, watch } from 'vue'

const KEY_SOUND = 'tl-pref-sound'
const KEY_VIBRATION = 'tl-pref-vibration'

function read(key, fallback) {
    try {
        const v = localStorage.getItem(key)
        return v === null ? fallback : v === '1'
    } catch {
        return fallback
    }
}

const isBrowser = typeof window !== 'undefined'
export const soundOn = ref(isBrowser ? read(KEY_SOUND, true) : false)
export const vibrationOn = ref(isBrowser ? read(KEY_VIBRATION, true) : false)
/** El teléfono puede vibrar (Android). En iPhone y en la PC no se muestra la opción. */
export const canVibrate = isBrowser && typeof navigator !== 'undefined' && typeof navigator.vibrate === 'function'

// ── Sonido ─────────────────────────────────────────────────────────────────────
let ctx = null
function audio() {
    if (!isBrowser) return null
    const AC = window.AudioContext || window.webkitAudioContext
    if (!AC) return null
    if (!ctx) ctx = new AC()
    if (ctx.state === 'suspended') ctx.resume().catch(() => {})
    return ctx
}

/** Una nota: frecuencia (o barrido from→to), duración, forma de onda y volumen, desde «at» segundos. */
function tone(ac, { from, to = from, dur, type = 'sine', gain = 0.15, at = 0 }) {
    const t0 = ac.currentTime + at
    const osc = ac.createOscillator()
    const g = ac.createGain()
    osc.type = type
    osc.frequency.setValueAtTime(from, t0)
    if (to !== from) osc.frequency.exponentialRampToValueAtTime(to, t0 + dur)
    g.gain.setValueAtTime(0.0001, t0)
    g.gain.exponentialRampToValueAtTime(gain, t0 + 0.01)
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur)
    osc.connect(g).connect(ac.destination)
    osc.start(t0)
    osc.stop(t0 + dur + 0.02)
}

/** Ruido filtrado (fuego, aire): banda que barre de f0 a f1 Hz en «dur» segundos. */
function noise(ac, { dur, f0, f1 = f0, q = 1, gain = 0.2, at = 0 }) {
    const t0 = ac.currentTime + at
    const len = Math.max(1, Math.floor(ac.sampleRate * dur))
    const buf = ac.createBuffer(1, len, ac.sampleRate)
    const data = buf.getChannelData(0)
    for (let i = 0; i < len; i++) data[i] = Math.random() * 2 - 1
    const src = ac.createBufferSource()
    src.buffer = buf
    const bp = ac.createBiquadFilter()
    bp.type = 'bandpass'
    bp.Q.value = q
    bp.frequency.setValueAtTime(f0, t0)
    if (f1 !== f0) bp.frequency.exponentialRampToValueAtTime(f1, t0 + dur)
    const g = ac.createGain()
    g.gain.setValueAtTime(0.0001, t0)
    g.gain.exponentialRampToValueAtTime(gain, t0 + Math.min(0.08, dur / 3))
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur)
    src.connect(bp).connect(g).connect(ac.destination)
    src.start(t0)
    src.stop(t0 + dur + 0.02)
}

const SOUNDS = {
    // Dos notas hacia arriba (mi → la), alegre y corto
    success: ac => {
        tone(ac, { from: 659, dur: 0.12, type: 'triangle', gain: 0.18 })
        tone(ac, { from: 880, dur: 0.22, type: 'triangle', gain: 0.18, at: 0.1 })
    },
    // Dos notas graves hacia abajo, sin ser agresivo
    fail: ac => {
        tone(ac, { from: 247, to: 220, dur: 0.14, type: 'sawtooth', gain: 0.06 })
        tone(ac, { from: 196, to: 165, dur: 0.24, type: 'sawtooth', gain: 0.06, at: 0.13 })
    },
    // Clic suave
    tap: ac => tone(ac, { from: 520, to: 420, dur: 0.05, type: 'sine', gain: 0.08 }),
    // «Pok» de madera, más grave y redondo que el clic de las opciones
    card: ac => {
        tone(ac, { from: 340, to: 170, dur: 0.08, type: 'triangle', gain: 0.22 })
        tone(ac, { from: 1200, to: 900, dur: 0.02, type: 'sine', gain: 0.05 })
    },
    // Golpe sordo: está bloqueado
    locked: ac => tone(ac, { from: 150, to: 110, dur: 0.1, type: 'square', gain: 0.04 }),
    // Par correcto: un «ding» corto
    pair: ac => tone(ac, { from: 988, dur: 0.12, type: 'triangle', gain: 0.14 }),
    // Par equivocado: zumbido disonante (dos notas casi iguales que «chocan»), para que se note el error
    miss: ac => {
        tone(ac, { from: 185, to: 175, dur: 0.22, type: 'sawtooth', gain: 0.07 })
        tone(ac, { from: 196, to: 186, dur: 0.22, type: 'sawtooth', gain: 0.07 })
    },
    // «Tok» doble y brillante: recoger la experiencia
    claim: ac => {
        tone(ac, { from: 420, to: 260, dur: 0.06, type: 'triangle', gain: 0.2 })
        tone(ac, { from: 1319, dur: 0.12, type: 'sine', gain: 0.07, at: 0.06 })
        tone(ac, { from: 1760, dur: 0.14, type: 'sine', gain: 0.05, at: 0.1 })
    },
    // Fuego: fogonazo que sube (aire) y unos chasquidos de leña
    fire: ac => {
        noise(ac, { dur: 0.7, f0: 300, f1: 2200, q: 0.8, gain: 0.35 })
        noise(ac, { dur: 0.9, f0: 700, f1: 500, q: 0.6, gain: 0.12, at: 0.15 })
        ;[0.25, 0.38, 0.52, 0.7, 0.83].forEach((at, i) =>
            noise(ac, { dur: 0.03, f0: 2500 + i * 400, q: 4, gain: 0.25, at }))
    },
    // Continuar al siguiente nivel: el arpegio final, rápido y corto
    advance: ac => {
        ;[523, 659, 784].forEach((f, i) => tone(ac, { from: f, dur: 0.08, type: 'triangle', gain: 0.15, at: i * 0.06 }))
        tone(ac, { from: 1047, dur: 0.22, type: 'triangle', gain: 0.16, at: 0.18 })
    },
    // Final exitoso: arpegio do-mi-sol-do que sube
    complete: ac => {
        ;[523, 659, 784].forEach((f, i) => tone(ac, { from: f, dur: 0.14, type: 'triangle', gain: 0.16, at: i * 0.11 }))
        tone(ac, { from: 1047, dur: 0.45, type: 'triangle', gain: 0.18, at: 0.33 })
        tone(ac, { from: 523, dur: 0.45, type: 'sine', gain: 0.08, at: 0.33 })
    },
}

// Vibraciones de al menos 40 ms: más cortas, muchos Android (Xiaomi, Samsung) no las hacen sentir.
// Tocar opciones y tarjetas no vibra (sería demasiado); solo resultados y momentos importantes.
const VIBRATIONS = {
    success: [50], fail: [100, 60, 100], pair: [40], miss: [120, 60, 120],
    locked: [40, 40, 40], complete: [60, 80, 60, 80, 150], fire: [60, 80, 120], advance: [50],
}

/** Suena y vibra según las preferencias. kind: 'success' | 'fail' | 'tap'. */
export function feedback(kind) {
    if (soundOn.value && SOUNDS[kind]) {
        try {
            const ac = audio()
            if (ac) SOUNDS[kind](ac)
        } catch { /* sin audio */ }
    }
    if (vibrationOn.value && canVibrate && VIBRATIONS[kind]) {
        try { navigator.vibrate(VIBRATIONS[kind]) } catch { /* sin vibración */ }
    }
}

/**
 * «Probar vibración» (Preferencias): vibra 300 ms al momento del toque y dice si el navegador aceptó la orden.
 *   'ok'          Chrome la aceptó: si no se sintió, la bloquea el teléfono (modo silencio, háptica apagada…).
 *   'rejected'    Chrome la rechazó (pestaña en segundo plano, sin toque previo o vibración bloqueada).
 *   'unsupported' este navegador no puede vibrar (iPhone, PC).
 * Ignora el interruptor de Vibración a propósito: es una prueba.
 */
export function testVibration() {
    if (!canVibrate) return 'unsupported'
    try {
        return navigator.vibrate([300]) ? 'ok' : 'rejected'
    } catch {
        return 'rejected'
    }
}

/** Datos del dispositivo para diagnosticar la vibración: navegador, sistema y si la app está instalada. */
export function deviceInfo() {
    if (!isBrowser) return ''
    const ua = navigator.userAgent || ''
    const chrome = ua.match(/Chrome\/(\d+)/)?.[1]
    const android = ua.match(/Android (\d+(?:\.\d+)?)/)?.[1]
    const installed = window.matchMedia?.('(display-mode: standalone)').matches
    return [chrome && `Chrome ${chrome}`, android && `Android ${android}`, installed ? 'app instalada' : 'navegador']
        .filter(Boolean).join(' · ')
}

/** Llamar una vez al iniciar la app (main.js): guarda las preferencias y suena al tocar opciones y fichas. */
export function setupFeedback() {
    if (!isBrowser) return
    watch(soundOn, on => { try { localStorage.setItem(KEY_SOUND, on ? '1' : '0') } catch { /* sin almacenamiento */ } })
    watch(vibrationOn, on => { try { localStorage.setItem(KEY_VIBRATION, on ? '1' : '0') } catch { /* sin almacenamiento */ } })
    // data-tl-sound="card|locked" (tarjetas de niveles y unidades); si no, «tap» en opciones y fichas (.tl-choice)
    document.addEventListener('click', (e) => {
        const marked = e.target?.closest?.('[data-tl-sound]')
        if (marked) { feedback(marked.getAttribute('data-tl-sound')); return }
        const el = e.target?.closest?.('.tl-choice')
        if (!el || el.disabled || el.getAttribute('aria-disabled') === 'true' || el.closest('[aria-hidden="true"]')) return
        feedback('tap')
    }, { capture: true })
}
