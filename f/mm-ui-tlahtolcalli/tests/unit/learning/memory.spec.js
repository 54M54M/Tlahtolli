import { describe, it, expect } from 'vitest'
import { buildMemoryDeck, MEMORY_PAIRS } from '../../../src/data/learning/memory.js'

const seen = [
    { word: 'atl', translation: 'agua' }, { word: 'tletl', translation: 'fuego' }, { word: 'calli', translation: 'casa' },
    { word: 'tepetl', translation: 'cerro' }, { word: 'xochitl', translation: 'flor' }, { word: 'citlalli', translation: 'estrella' },
    { word: 'tochtli', translation: 'conejo' }, { word: 'āyōtl', translation: 'agua' },
]

describe('buildMemoryDeck', () => {
    it('arma 6 pares: cada par con su palabra y su traducción', () => {
        const deck = buildMemoryDeck(seen)
        expect(deck).toHaveLength(MEMORY_PAIRS * 2)
        for (let p = 0; p < MEMORY_PAIRS; p++) {
            const cards = deck.filter(c => c.pair === p)
            expect(cards.map(c => c.side).sort()).toEqual(['meaning', 'word'])
        }
        expect(new Set(deck.map(c => c.id)).size).toBe(deck.length)
    })

    it('no repite traducciones (dos cartas iguales confundirían el par)', () => {
        const meanings = buildMemoryDeck(seen, 7).filter(c => c.side === 'meaning').map(c => c.text)
        expect(new Set(meanings).size).toBe(meanings.length)
    })

    it('sin al menos 3 pares no hay memorama', () => {
        expect(buildMemoryDeck(seen.slice(0, 2))).toEqual([])
        expect(buildMemoryDeck([])).toEqual([])
    })
})
