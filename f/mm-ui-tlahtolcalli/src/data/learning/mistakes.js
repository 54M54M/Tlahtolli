// Repaso de errores: qué palabras del vocabulario falla y acierta el usuario en cada lección.
// Al terminar se manda al servidor (POST /api/repaso/errores); el Tianquiz ofrece repasar las que más falla.
import { mistakesApi } from '../../api/apiClient.js'
import { normalize, splitNote, vocabList } from './lessonPlan.js'
import { answerOf } from './promptHints.js'

const bare = (s) => normalize(String(s ?? '').replace(/[¿?¡!.,;:]/g, ''))

/**
 * Palabra del vocabulario a la que se refiere un ejercicio, o null.
 * Generados: vocabWord. De la base: la respuesta en el idioma o el texto de la burbuja, si es una entrada del vocabulario.
 */
export function mistakeWord(ex, vocabulary = []) {
    if (!ex || ex.type === 'match' || ex.type === 'tip') return null
    const list = vocabList(vocabulary)
    if (ex.vocabWord) return ex.vocabWord
    const candidates = [answerOf(ex), splitNote(ex.answer).text]
    for (const c of candidates) {
        const k = bare(c)
        if (!k) continue
        const hit = list.find((v) => bare(v.word) === k)
        if (hit) return hit.word
    }
    return null
}

/** Registro de una lección: miss/hit por ejercicio y send() al terminar (sin conexión no se manda). */
export function mistakeLog() {
    const misses = new Set()
    const hits = new Set()
    return {
        note(word, correct) {
            if (!word) return
            if (correct) hits.add(word)
            else misses.add(word)
        },
        get misses() { return [...misses] },
        get hits() { return [...hits].filter((w) => !misses.has(w)) },
        async send() {
            if (!misses.size && !hits.size) return
            try {
                await mistakesApi.record([...misses], [...hits].filter((w) => !misses.has(w)))
            } catch { /* sin conexión o error: no es importante, se pierde esta vez */ }
        },
    }
}
