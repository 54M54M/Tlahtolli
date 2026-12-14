// Mensaje al terminar una lección (CompletionMessage): título + frase según aciertos, tiempo y EXP.
// Los textos viven en los .json de idioma (js.lessonResult.<tipo><n>.titulo / .frase); aquí solo se elige.
import { t as tr } from '../../i18n/index.js'

/** Cuántas frases hay de cada tipo (lessonResult.<tipo>1..n en es.json y en.json) */
export const RESULT_LINES = {
    perfectoVeloz: 3,
    perfecto: 3,
    puntaje: 2,
    veloz: 3,
    bien: 3,
    paciencia: 2,
    vasBien: 3,
    sigue: 3,
}

export const FAST_SECONDS = 150   // 2:30 o menos = rápido
export const SLOW_SECONDS = 600   // 10 minutos o más = con calma
export const HIGH_XP = 90

/** Tipo de mensaje: el primero que cumpla, de mejor a peor. */
export function resultKind({ performance = 0, seconds = 0, xp = 0 } = {}) {
    const fast = seconds > 0 && seconds <= FAST_SECONDS
    if (performance >= 1 && fast) return 'perfectoVeloz'
    if (performance >= 1) return 'perfecto'
    if (performance >= 0.9 && xp >= HIGH_XP) return 'puntaje'
    if (performance >= 0.8 && fast) return 'veloz'
    if (performance >= 0.8) return 'bien'
    if (seconds >= SLOW_SECONDS) return 'paciencia'
    if (performance >= 0.6) return 'vasBien'
    return 'sigue'
}

/** { kind, title, text } con una de las frases del tipo al azar. */
export function resultMessage(stats, rnd = Math.random) {
    const kind = resultKind(stats)
    const n = 1 + Math.floor(rnd() * RESULT_LINES[kind])
    return {
        kind,
        title: tr(`js.lessonResult.${kind}${n}.titulo`),
        text: tr(`js.lessonResult.${kind}${n}.frase`),
    }
}

/** Conteo animado 0 → final (ease-out). onStep recibe el número; devuelve una función para cancelar. */
export function countUp(final, onStep, { duration = 1200, delay = 250 } = {}) {
    const target = Math.max(0, Math.round(Number(final) || 0))
    const reduce = typeof window === 'undefined' || !window.requestAnimationFrame
        || window.matchMedia?.('(prefers-reduced-motion: reduce)')?.matches
    if (reduce || target === 0) { onStep(target); return () => {} }
    let raf = 0
    let start = 0
    const timer = setTimeout(() => {
        start = Date.now()
        const frame = () => {
            const k = Math.min(1, (Date.now() - start) / duration)
            onStep(Math.round(target * (1 - Math.pow(1 - k, 3))))
            if (k < 1) raf = requestAnimationFrame(frame)
        }
        raf = requestAnimationFrame(frame)
    }, delay)
    onStep(0)
    return () => { clearTimeout(timer); cancelAnimationFrame(raf) }
}
