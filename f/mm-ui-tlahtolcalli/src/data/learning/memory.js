// src/data/learning/memory.js
// Memorama del Centro de práctica: pares palabra (lengua) ↔ traducción (español) con palabras ya vistas.
import { normalize, shuffle, translationsOf, vocabList } from './lessonPlan.js'

export const MEMORY_PAIRS = 6
export const MEMORY_MIN_PAIRS = 3

/**
 * Cartas revueltas: [{ id, pair, side: 'word' | 'meaning', text }]. Sin palabras ni traducciones repetidas
 * (dos cartas iguales confundirían el par). Lista vacía si no alcanzan MEMORY_MIN_PAIRS.
 */
export function buildMemoryDeck(seen, pairs = MEMORY_PAIRS, rnd = Math.random) {
    const usedMeaning = new Set()
    const chosen = []
    for (const v of shuffle(vocabList(seen), rnd)) {
        const meaning = translationsOf(v.translation)[0]
        const key = normalize(meaning)
        if (!meaning || usedMeaning.has(key) || key === normalize(v.word)) continue
        usedMeaning.add(key)
        chosen.push({ word: v.word, meaning })
        if (chosen.length === pairs) break
    }
    if (chosen.length < MEMORY_MIN_PAIRS) return []
    const cards = chosen.flatMap((p, i) => [
        { pair: i, side: 'word', text: p.word },
        { pair: i, side: 'meaning', text: p.meaning },
    ])
    return shuffle(cards, rnd).map((c, id) => ({ id, ...c }))
}
