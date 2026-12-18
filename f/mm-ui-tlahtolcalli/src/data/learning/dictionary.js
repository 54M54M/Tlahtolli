// src/data/learning/dictionary.js
// Diccionario del Centro de práctica: las palabras de las unidades que ya abriste (no adelanta contenido),
// con traducción, pronunciación y desglose. La búsqueda ignora mayúsculas, acentos, macrones y saltillos.
import { getLevels, getUnits, getVocabulary } from './learning.js'
import { vocabList } from './lessonPlan.js'

/** Sin mayúsculas, acentos, macrones ni saltillos (', ʼ): «Kēn» → «ken», «Ja'» → «ja». */
export function fold(text) {
    return String(text ?? '')
        .normalize('NFD')
        .replace(/\p{M}/gu, '')
        .replace(/['’ʼ`´]/g, '')
        .toLowerCase()
        .trim()
}

/** «a = b; c = d» → [['a', 'b'], ['c', 'd']] (para mostrar el desglose renglón por renglón). */
export function breakdownParts(breakdown) {
    if (!breakdown) return []
    return String(breakdown).split(';').map(p => p.trim()).filter(Boolean).map(p => {
        const i = p.indexOf('=')
        return i < 0 ? [p, ''] : [p.slice(0, i).trim(), p.slice(i + 1).trim()]
    })
}

/** Filtra por nivel (null = todos) y por texto en la palabra o en la traducción. */
export function searchDictionary(entries, { text = '', level = null } = {}) {
    const q = fold(text)
    return entries.filter(e =>
        (level === null || e.level === level)
        && (!q || fold(e.word).includes(q) || fold(e.translation).includes(q)))
}

/** [{ word, translation, pronunciation, breakdown, level }] de las unidades abiertas, sin repetir palabras. */
export async function loadDictionary() {
    const levels = (await getLevels()).filter(l => !l.locked).sort((a, b) => a.levelNum - b.levelNum)
    const units = []
    for (const level of levels) {
        const list = (await getUnits(level.id)).filter(u => !u.locked)
        list.forEach(u => units.push({ id: u.id, level: level.levelNum }))
    }
    const vocabs = await Promise.all(units.map(u => getVocabulary(u.id, { optional: true }).catch(() => null)))
    const seen = new Set()
    const out = []
    vocabs.forEach((v, i) => {
        vocabList(v).forEach(e => {
            const key = fold(e.word)
            if (seen.has(key)) return
            seen.add(key)
            out.push({
                word: e.word,
                translation: e.translation,
                pronunciation: e.pronunciation || '',
                breakdown: e.breakdown || '',
                level: units[i].level,
            })
        })
    })
    return out
}
