import { describe, it, expect } from 'vitest'
import { alphabetGroups } from '@/data/repositories/SyllabaryRepository.js'

describe('alphabetGroups', () => {
    it('agrupa los tipos sin sección propia, en orden, con su título', () => {
        const groups = alphabetGroups([
            { type: 'vowel', letter: 'a' },
            { type: 'cutVowel', letter: "a'" },
            { type: 'cutVowel', letter: "e'" },
            { type: 'brokenVowel', letter: 'aa' },
            { type: 'consonant', letter: 'b' },
            { type: 'tono', letter: 'á', groupTitle: 'Tonos', groupNote: 'El acento marca el tono alto' },
        ])
        expect(groups.map(g => g.title)).toEqual(['Vocales cortadas', 'Vocales quebradas', 'Tonos'])
        expect(groups[0].letters.map(l => l.letter)).toEqual(["a'", "e'"])
        expect(groups[2].note).toBe('El acento marca el tono alto')
    })

    it('sin tipos extra: nada', () => {
        expect(alphabetGroups([{ type: 'vowel', letter: 'a' }, { type: 'longVowel', letter: 'aa' }])).toEqual([])
    })
})
