// Pistas (tooltip) del texto de la burbuja en lecciones y nivel rápido (components/lesson/ProcessedText.vue).
//  1. Si la frase completa es una entrada del vocabulario (en el idioma o en español), la pista es esa entrada.
//     Cuando hay varias formas («¿cómo estás?» conservada, común, otra), se usa la de la nota de la burbuja.
//  2. Si no, palabra por palabra, solo con coincidencias exactas.
// Antes se buscaba «contenido en»: «¿cómo» encontraba la primera frase con «cómo» y mostraba otra respuesta.
import { normalize, splitNote, translationsOf } from './lessonPlan.js'

const same = (a, b) => normalize(a) !== '' && normalize(a) === normalize(b)
const noteOf = (item) => splitNote(item?.translation).note

/** ¿La traducción de la entrada dice exactamente esto? (cualquiera de sus formas, sin aclaraciones) */
function meansExactly(item, text) {
    if (!item?.translation) return false
    const alts = translationsOf(splitNote(item.translation).text)
    return alts.some((t) => same(t, text))
}

/** Entre varias formas de la misma frase, la que pide la burbuja («forma común», «otra forma»…). */
function pickByNote(items, note) {
    if (items.length <= 1) return items[0] ?? null
    const n = normalize(note || '')
    return items.find((i) => normalize(noteOf(i)) === n) ?? items.find((i) => !noteOf(i)) ?? items[0]
}

/** Entrada de la frase completa o null. */
export function wholeMatch(text, vocabulary = [], note = '') {
    const list = asArray(vocabulary)
    const native = list.filter((i) => same(i.word, text))
    if (native.length) return pickByNote(native, note)
    return pickByNote(list.filter((i) => meansExactly(i, text)), note)
}

/** Entrada de una palabra suelta (exacta) o null. */
export function wordMatch(word, vocabulary = []) {
    const list = asArray(vocabulary)
    return list.find((i) => same(i.word, word)) ?? list.find((i) => meansExactly(i, word)) ?? null
}

/**
 * Segmentos para pintar: [{ text, isWord, item }]. Espacios y signos van como texto normal.
 * Con la frase completa encontrada: un solo segmento con toda la frase.
 */
export function segmentPrompt(text, vocabulary = [], note = '') {
    if (!text) return []
    const whole = wholeMatch(text, vocabulary, note)
    if (whole) return [{ text, isWord: true, item: whole }]
    return String(text).split(/(\s+|[.,!?;:¿¡])/).filter((w) => w !== '').map((w) => {
        if (w.trim() === '' || /^[.,!?;:¿¡]$/.test(w)) return { text: w, isWord: false, item: null }
        return { text: w, isWord: true, item: wordMatch(w, vocabulary) }
    })
}

function asArray(vocabulary) {
    if (Array.isArray(vocabulary)) return vocabulary.filter((i) => i && i.word)
    return Object.keys(vocabulary || {}).map((word) => ({ word, ...vocabulary[word] }))
}
