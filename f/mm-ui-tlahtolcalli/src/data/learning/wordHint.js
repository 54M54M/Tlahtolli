// src/data/learning/wordHint.js
// Mensaje de ayuda «Toca las palabras subrayadas…» bajo la burbuja del ejercicio.
// Solo sale en: la lección de bienvenida, la primera lección de cada curso (nivel 1, unidad 1) y el primer nivel rápido.
// En esa pantalla se quita al tocar una palabra subrayada (o el mensaje).
import { ref } from 'vue'

/** Ya se quitó en la pantalla actual (cada vista lo reinicia al abrirse). */
export const wordHintSeen = ref(false)

export function resetWordHint() {
    wordHintSeen.value = false
}

export function markWordHintSeen() {
    wordHintSeen.value = true
}

// Primer nivel rápido: se marca al empezar el primero, en este dispositivo
const QUICK_KEY = 'tl-pista-nivel-rapido'

export function isFirstQuickLevel() {
    try { return localStorage.getItem(QUICK_KEY) !== '1' } catch { return true }
}

export function markFirstQuickLevelDone() {
    try { localStorage.setItem(QUICK_KEY, '1') } catch { /* sin almacenamiento: vuelve a salir */ }
}
