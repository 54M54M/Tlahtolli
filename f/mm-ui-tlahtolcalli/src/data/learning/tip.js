// src/data/learning/tip.js
// «Un consejo» (ronda de corrección de keepGoing): antes de repetir un ejercicio fallado, se comparan la respuesta
// correcta y la que eligió, con su significado y la explicación del curso, y se hace un mini ejercicio de 2 opciones.
// Todo sale de datos que ya existen (ejercicio + vocabulario de la unidad); no inventa reglas de gramática.
import { normalize, translationsOf } from './lessonPlan.js'
import { t as tr } from '../../i18n/index.js'

/** Texto de la respuesta que dio el usuario (para guardarlo en la copia "Error anterior"). */
export function answerText(ex, { selected = null, text = '', tiles = [] } = {}) {
    if (!ex) return ''
    if (ex.type === 'multiple-choice') return selected == null ? '' : String(ex.options?.[selected] ?? '')
    if (ex.type === 'fill-blank') return String(text ?? '').trim()
    if (ex.type === 'word-bank') return tiles.join(' ').trim()
    return ''
}

/** Respuesta correcta del ejercicio como texto. */
export function correctText(ex) {
    if (!ex) return ''
    if (ex.type === 'multiple-choice') return String(ex.options?.[ex.correctAnswer] ?? '')
    if (ex.type === 'fill-blank') return String(Array.isArray(ex.correctAnswer) ? ex.correctAnswer[0] : ex.correctAnswer ?? '')
    if (ex.type === 'word-bank') return String(ex.accepted?.[0] ?? '')
    return ''
}

/** Significado de un texto según el vocabulario: de la lengua → español, o de español → lengua. */
export function meaningOf(text, vocab = []) {
    const key = normalize(text)
    if (!key) return ''
    const byWord = vocab.find(v => normalize(v.word) === key)
    // Tal como está en el curso (con sus aclaraciones), solo el primer significado: "bien / bueno" → "bien"
    if (byWord) return String(byWord.translation ?? '').split(/\s+\/\s+/)[0].trim()
    const byNative = vocab.find(v => translationsOf(v.translation).some(t => normalize(t) === key))
    return byNative ? byNative.word : ''
}

/**
 * Qué cambia entre las dos: { same, a, b, where } con where = 'end' (cambia el final), 'start' (el inicio) o null.
 * same es la parte igual; a y b, lo distinto de la correcta y de la elegida.
 */
export function diffParts(correct, chosen) {
    const A = String(correct), B = String(chosen)
    const a = A.toLocaleLowerCase('es'), b = B.toLocaleLowerCase('es')
    let p = 0
    while (p < a.length && p < b.length && a[p] === b[p]) p++
    if (p >= 2 && p < A.length && p < B.length) return { same: A.slice(0, p), a: A.slice(p), b: B.slice(p), where: 'end' }
    let s = 0
    while (s < a.length && s < b.length && a[a.length - 1 - s] === b[b.length - 1 - s]) s++
    if (s >= 2 && s < A.length && s < B.length) return { same: A.slice(A.length - s), a: A.slice(0, A.length - s), b: B.slice(0, B.length - s), where: 'start' }
    return { same: '', a: A, b: B, where: null }
}

const INTRO = {
    end: tr('js.tip.seParecenPeroCambiaEl'),
    start: tr('js.tip.seParecenPeroCambiaEl2'),
    none: tr('js.tip.fijateEnElSignificadoDe'),
}

/**
 * Consejo para un ejercicio fallado (ex.chosen = lo que respondió). null si no hay con qué armarlo:
 * pares, sin respuesta, la misma respuesta, o sin explicación ni significados.
 */
export function buildTip(ex, vocab = [], rnd = Math.random) {
    if (!ex || ex.type === 'match') return null
    const correct = correctText(ex).trim()
    const chosen = String(ex.chosen ?? '').trim()
    if (!correct || !chosen || normalize(correct) === normalize(chosen)) return null
    const correctMeaning = meaningOf(correct, vocab)
    const chosenMeaning = meaningOf(chosen, vocab)
    const explanation = String(ex.explanation ?? '').trim()
    if (!explanation && !correctMeaning && !chosenMeaning) return null
    const diff = diffParts(correct, chosen)
    const prompt = String(ex.answer ?? '').trim() || correctMeaning || String(ex.question ?? '').trim()
    const options = rnd() < 0.5 ? [correct, chosen] : [chosen, correct]
    return {
        intro: INTRO[diff.where || 'none'],
        diff,
        correct: { text: correct, meaning: correctMeaning, note: explanation },
        chosen: { text: chosen, meaning: chosenMeaning },
        prompt,
        options,
        correctIndex: options.indexOf(correct),
    }
}

/** Máximo de «Un consejo» por lección: muestran la respuesta entre 2 opciones, así que no deben volverse un atajo. */
export const MAX_TIPS = 3

/**
 * Inserta un paso «Un consejo» antes de cada ejercicio de la ronda de corrección que tenga con qué armarlo,
 * sin pasar de MAX_TIPS en toda la lección (cuenta los que ya hay en la lista). Devuelve una lista nueva.
 */
export function insertTips(list, fromIndex, vocab = [], rnd = Math.random) {
    let left = MAX_TIPS - list.filter(ex => ex?.type === 'tip').length
    const out = list.slice(0, fromIndex + 1)
    for (const ex of list.slice(fromIndex + 1)) {
        if (left > 0 && ex?.freeRound && ex.type !== 'tip' && !ex.tipShown) {
            const tip = buildTip(ex, vocab, rnd)
            if (tip) {
                out.push({ type: 'tip', question: tr('js.tip.unConsejo'), tip, freeRound: true, isRetry: true })
                left--
                out.push({ ...ex, tipShown: true })
                continue
            }
        }
        out.push(ex)
    }
    return out
}
