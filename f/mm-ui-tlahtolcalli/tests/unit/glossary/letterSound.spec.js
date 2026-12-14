import { describe, it, expect } from 'vitest'
import { letterSound, syllableSounds } from '@/data/glossary/letterSound.js'

describe('sonido de las letras', () => {
    it('muestra el sonido solo si cambia', () => {
        expect(letterSound({ letter: 'x', pronunciation: 'sh' })).toBe('sh')
        expect(letterSound({ letter: 'b', pronunciation: 'b' })).toBe('')
        expect(letterSound({ letter: "a'", pronunciation: 'a + pausa' })).toBe('a + pausa')
        // vocales largas: siempre su sonido, en todos los idiomas
        expect(letterSound({ type: 'brokenVowel', letter: 'aa', pronunciation: 'aa' })).toBe('aa')
        expect(letterSound({ type: 'longVowel', letter: 'uu', pronunciation: 'uu' })).toBe('uu')
        expect(letterSound({ type: 'longVowel', letter: 'ā', pronunciation: 'aa' })).toBe('aa')
    })

    it('sílabas con su sonido: xa = sha', () => {
        const x = { type: 'consonant', letter: 'x', pronunciation: 'sh', syllables: { a: 'xa', e: 'xe' } }
        expect(syllableSounds(x)).toEqual([{ written: 'xa', sound: 'sha' }, { written: 'xe', sound: 'she' }])
        const qu = { type: 'consonant', letter: 'qu', pronunciation: 'k', syllables: { a: null, e: 'que', i: 'qui' } }
        expect(syllableSounds(qu).map((s) => s.sound)).toEqual(['ke', 'ki'])
        const b = { type: 'consonant', letter: 'b', pronunciation: 'b', syllables: { a: 'ba' } }
        expect(syllableSounds(b)).toEqual([{ written: 'ba', sound: '' }])
    })

    it('silabario: dígrafos y sílabas con su sonido entre paréntesis', () => {
        const kw = { type: 'digraph', letter: 'kw', pronunciation: 'kw', syllables: { a: 'kwa', e: 'kwe' } }
        expect(syllableSounds(kw)).toEqual([{ written: 'kwa', sound: '' }, { written: 'kwe', sound: '' }])
        const x = { type: 'consonant', letter: 'x', pronunciation: 'sh', syllables: { a: 'xa (sha)', i: 'xi' } }
        expect(syllableSounds(x)).toEqual([{ written: 'xa', sound: 'sha' }, { written: 'xi', sound: 'shi' }])
    })
})
