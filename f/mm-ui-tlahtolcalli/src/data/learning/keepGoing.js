import { t as tr } from '../../i18n/index.js'
// src/data/learning/keepGoing.js
// keepGoing: ánimo cuando la lección se complica.
//   · 2 errores seguidos → un mensaje de ánimo (si los mensajes de motivación están encendidos)
//   · 3 o más seguidos   → ronda de corrección: los ejercicios fallados (los "Error anterior" que estaban al final)
//     pasan a ser los siguientes y no gastan energía; antes de cada uno, «Un consejo» (tip.js) si se puede armar.
//     Si ya está en la ronda, no se vuelve a ofrecer. La pantalla (KeepGoing.vue) es una vista completa, no un modal.

export const CHEER_AT = 2
export const CORRECT_AT = 3

/** Errores seguidos después de una respuesta. */
export function nextMissStreak(prev, correct) {
    return correct ? 0 : (prev || 0) + 1
}

/**
 * Qué mostrar antes del siguiente ejercicio: 'cheer' · 'correct' · null.
 * @param missStreak     errores seguidos
 * @param pendingRetries ejercicios fallados que siguen pendientes (al final de la lección)
 * @param correcting     ya está en la ronda de corrección
 * @param cheer          mensajes de motivación encendidos
 * @param remaining      quedan ejercicios después del actual
 */
export function keepGoingStep(missStreak, { pendingRetries = 0, correcting = false, cheer = true, remaining = true } = {}) {
    if (!remaining) return null
    if (missStreak >= CORRECT_AT && pendingRetries > 0 && !correcting) return 'correct'
    if (missStreak === CHEER_AT && cheer) return 'cheer'
    return null
}

/** Ejercicios fallados pendientes después de la posición actual. */
export function pendingRetries(list, currentIndex) {
    return list.slice(currentIndex + 1).filter(ex => ex?.isRetry).length
}

/**
 * Ronda de corrección: los fallados que esperaban al final pasan justo después del actual, marcados como gratis.
 * Devuelve una lista nueva (no cambia la original).
 */
export function startCorrectionRound(list, currentIndex) {
    const head = list.slice(0, currentIndex + 1)
    const rest = list.slice(currentIndex + 1)
    const retries = rest.filter(ex => ex?.isRetry).map(ex => ({ ...ex, freeRound: true }))
    const others = rest.filter(ex => !ex?.isRetry)
    return [...head, ...retries, ...others]
}

const pick = (list, rnd = Math.random) => list[Math.floor(rnd() * list.length)]

export const CHEERS = [
    tr('js.keepGoing.equivocarseEsParteDeAprender'),
    tr('js.keepGoing.respiraCadaErrorTeAcerca'),
    tr('js.keepGoing.vasBienFijateEnLas'),
    tr('js.keepGoing.nadieNaceSabiendoSigueQue'),
]

export function cheerMessage(rnd = Math.random) {
    return pick(CHEERS, rnd)
}
