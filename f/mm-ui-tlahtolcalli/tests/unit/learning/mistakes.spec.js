import { describe, it, expect } from 'vitest'
import { mistakeWord } from '@/data/learning/mistakes.js'
import { buildMistakesReview } from '@/data/learning/lessonPlan.js'
import { frameArt, FRAME_IDS } from '@/data/account/frameArt.js'

const vocab = [
    { word: "Xi nuu xou'?", translation: '¿cómo estás? (forma tradicional)' },
    { word: 'Xneza', translation: 'bien' },
    { word: 'Lii', translation: 'tú' },
    { word: 'Naa', translation: 'yo' },
    { word: 'Laabe', translation: 'él / ella' },
]

describe('repaso de errores', () => {
    it('la palabra del ejercicio: generado, opción correcta o burbuja', () => {
        expect(mistakeWord({ type: 'multiple-choice', vocabWord: 'Xneza' }, vocab)).toBe('Xneza')
        expect(mistakeWord({ type: 'multiple-choice', answer: '¿Cómo estás?', options: ['Lii', "Xi nuu xou'?"], correctAnswer: 1 }, vocab)).toBe("Xi nuu xou'?")
        expect(mistakeWord({ type: 'fill-blank', answer: 'Lii', correctAnswer: ['tú'] }, vocab)).toBe('Lii')
        expect(mistakeWord({ type: 'match' }, vocab)).toBe(null)
        expect(mistakeWord({ type: 'multiple-choice', answer: 'algo raro', options: ['x'], correctAnswer: 0 }, vocab)).toBe(null)
    })

    it('arma un ejercicio por palabra fallada', () => {
        const exs = buildMistakesReview({ focus: vocab.slice(0, 2), seen: vocab, count: 6, rnd: () => 0.3 })
        const words = exs.filter((e) => e.type === 'multiple-choice').map((e) => e.vocabWord)
        expect(words).toEqual(["Xi nuu xou'?", 'Xneza'])
        expect(exs.every((e) => e.badge === 'mistake' || e.type === 'match')).toBe(true)
    })
})

describe('marcos', () => {
    it('cada marco con dibujo, salvo «sin marco»', () => {
        for (const id of FRAME_IDS.filter((f) => f !== 'none')) expect(frameArt(id), id).toContain('<')
        expect(frameArt('none')).toBe('')
        expect(frameArt('raro')).toBe('')
    })
})
