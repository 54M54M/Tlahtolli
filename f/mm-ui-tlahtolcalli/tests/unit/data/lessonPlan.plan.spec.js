import { describe, it, expect } from 'vitest'
import {
    buildLessonPlan, completeChoices, pickDistractors, matchExercise, mistakeRetry,
    normalize, isQuestion, translationsOf, OPTIONS, BADGE,
} from '@/data/learning/lessonPlan.js'
import { seeded } from '../helpers.js'

// Vocabulario de prueba (zapoteco del Istmo, nivel 1)
const UNIT = [
    { word: "Xi nuu xou'?", translation: '¿cómo estás?' },
    { word: "Xi modo nuulu'?", translation: '¿cómo estás? (forma común)' },
    { word: 'Xneza', translation: 'bien / bueno' },
    { word: 'Galán', translation: 'bien (forma común)' },
    { word: 'Nuaa xneza', translation: 'estoy bien' },
    { word: 'Lii ya?', translation: '¿y tú?' },
    { word: 'Sicarú beda ndaalu', translation: 'bienvenido(a) / pase' },
]
const REVIEW = [
    { word: 'Padiuxi', translation: 'hola' },
    { word: "Cadu'yanu", translation: 'nos vemos' },
    { word: 'Guixi', translation: 'mañana' },
    { word: "Co'", translation: 'no' },
    { word: "Ya'", translation: 'sí' },
]
const meaningsOf = word => {
    const v = [...UNIT, ...REVIEW].find(x => x.word === word)
    return v ? translationsOf(v.translation).map(normalize) : []
}

describe('pickDistractors', () => {
    it('no repite ni incluye la correcta', () => {
        const out = pickDistractors('Kwalli', ['kwalli', 'Notlah', 'Notlah', 'Ximopanōlti'], 3, seeded())
        expect(out).toHaveLength(2)
        expect(out.map(normalize)).not.toContain('kwalli')
    })

    it('prefiere distractores del mismo tipo (pregunta con pregunta)', () => {
        const out = pickDistractors('¿a?', ['b', '¿c?', 'd', '¿e?'], 2, seeded())
        expect(out.every(isQuestion)).toBe(true)
    })
})

describe('completeChoices', () => {
    it('completa a 4 opciones y conserva la correcta', () => {
        const ex = { type: 'multiple-choice', answer: 'hola', options: ['Padiuxi', 'Guixi'], correctAnswer: 0 }
        const out = completeChoices(ex, REVIEW, seeded())
        expect(out.options).toHaveLength(OPTIONS)
        expect(out.options[out.correctAnswer]).toBe('Padiuxi')
    })

    it('separa la aclaración de la burbuja', () => {
        const ex = { type: 'multiple-choice', answer: '¿Cómo estás? (otra forma)', options: ['A?', 'B?', 'C?', 'D?'], correctAnswer: 1 }
        const out = completeChoices(ex, [], seeded())
        expect(out.answer).toBe('¿Cómo estás?')
        expect(out.note).toBe('otra forma')
        expect(out.options[out.correctAnswer]).toBe('B?')
    })

    it('quita fichas de distracción con paréntesis sueltos', () => {
        const ex = { type: 'word-bank', tiles: ['el', 'nombre', '(de', 'ella)', 'casa'], accepted: ['el nombre'] }
        expect(completeChoices(ex, []).tiles).toEqual(['el', 'nombre', 'casa'])
    })

    it('deja igual lo que no es opción múltiple', () => {
        const ex = { type: 'fill-blank', answer: 'x ___', correctAnswer: ['y'] }
        expect(completeChoices(ex, [])).toEqual(ex)
    })
})

describe('matchExercise', () => {
    it('arma de 4 a 5 parejas sin traducciones que se confundan', () => {
        const out = matchExercise([...UNIT, ...REVIEW], seeded())
        expect(out.type).toBe('match')
        expect(out.pairs.length).toBeGreaterThanOrEqual(4)
        expect(out.pairs.length).toBeLessThanOrEqual(5)
        const meanings = out.pairs.map(p => normalize(p.meaning))
        expect(new Set(meanings).size).toBe(meanings.length)
        expect([...out.left].sort()).toEqual(out.pairs.map((_, i) => i))
        expect([...out.right].sort()).toEqual(out.pairs.map((_, i) => i))
    })

    it('sin 4 parejas posibles no sale', () => {
        expect(matchExercise(REVIEW.slice(0, 3), seeded())).toBeNull()
    })
})

describe('mistakeRetry', () => {
    it('marca el error y mantiene la respuesta correcta al revolver', () => {
        const ex = { type: 'multiple-choice', options: ['a', 'b', 'c', 'd'], correctAnswer: 2 }
        const out = mistakeRetry(ex, seeded(3))
        expect(out.badge).toBe(BADGE.MISTAKE)
        expect(out.isRetry).toBe(true)
        expect(out.options[out.correctAnswer]).toBe('c')
        expect(ex.options).toEqual(['a', 'b', 'c', 'd'])
    })
})

describe('buildLessonPlan', () => {
    const plans = Array.from({ length: 40 }, (_, seed) =>
        buildLessonPlan({ exercises: [], vocabulary: UNIT, review: REVIEW, languageName: 'zapoteco', rnd: seeded(seed + 1) }))

    it('sin vocabulario devuelve solo los ejercicios de la base', () => {
        const authored = [{ type: 'fill-blank', answer: 'x ___', correctAnswer: ['y'] }]
        expect(buildLessonPlan({ exercises: authored, vocabulary: [] })).toEqual([{ ...authored[0], generated: false }])
    })

    it('empieza presentando palabras nuevas y numera los pasos', () => {
        for (const plan of plans) {
            expect(plan[0].badge).toBe(BADGE.NEW)
            plan.forEach((ex, i) => expect(ex.planIndex).toBe(i))
        }
    })

    it('la opción múltiple siempre tiene 4 opciones distintas y una sola correcta', () => {
        for (const ex of plans.flat().filter(e => e.type === 'multiple-choice')) {
            expect(ex.options).toHaveLength(OPTIONS)
            expect(new Set(ex.options.map(normalize)).size).toBe(OPTIONS)
            expect(ex.correctAnswer).toBeGreaterThanOrEqual(0)
        }
    })

    it('no pone sinónimos de la correcta como distractores', () => {
        for (const ex of plans.flat().filter(e => e.type === 'multiple-choice' && e.vocabWord)) {
            const mine = new Set(meaningsOf(ex.vocabWord).map(m => m.replace(/\(.*?\)/g, '').trim()))
            ex.options.forEach((o, i) => {
                if (i === ex.correctAnswer) return
                const theirs = meaningsOf(o).map(m => m.replace(/\(.*?\)/g, '').trim())
                expect(theirs.some(m => mine.has(m)), `${ex.vocabWord} vs ${o}`).toBe(false)
            })
        }
    })

    it('las opciones siguen los signos de la burbuja', () => {
        for (const ex of plans.flat().filter(e => e.type === 'multiple-choice')) {
            const q = ex.options.filter(isQuestion).length
            expect(q === 0 || q === OPTIONS).toBe(true)
        }
    })

    it('las fichas siempre alcanzan para armar una respuesta aceptada', () => {
        for (const ex of plans.flat().filter(e => e.type === 'word-bank')) {
            const tiles = ex.tiles.map(t => t.toLocaleLowerCase('es'))
            const fits = ex.accepted.some(a => normalize(a).split(' ').every(t => tiles.includes(t)))
            expect(fits, ex.answer).toBe(true)
            // Nada de paréntesis sueltos como "(de" o "ella)"; "bienvenido(a)" sí es una ficha válida
            expect(ex.tiles.some(t => /^\(|^[^(]*\)$/.test(t)), ex.tiles.join(' ')).toBe(false)
        }
    })

    it('la aclaración va en "note", no en la burbuja', () => {
        const withNotes = plans.flat().filter(e => e.note)
        expect(withNotes.length).toBeGreaterThan(0)
        withNotes.forEach(e => expect(e.answer).not.toMatch(/\(forma común\)/))
    })
})
