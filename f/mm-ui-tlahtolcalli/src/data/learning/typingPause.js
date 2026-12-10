// «No puedo escribir ahora»: salta los ejercicios de escribir (fill-blank) por un rato.
// Pensado para quien usa la app en computadora y no puede teclear macrones o signos especiales.
// Se guarda en el navegador: vale para todas las lecciones durante ese tiempo.
const KEY = 'tl-typing-paused-until'
export const TYPING_PAUSE_MIN = 15

export function pauseTyping(minutes = TYPING_PAUSE_MIN) {
    try { localStorage.setItem(KEY, String(Date.now() + minutes * 60_000)) } catch { /* sin almacenamiento */ }
}

export function typingPaused() {
    try { return Number(localStorage.getItem(KEY) || 0) > Date.now() } catch { return false }
}

/** Ejercicios que piden escribir con el teclado */
export const isTypingExercise = (ex) => ex?.type === 'fill-blank'
