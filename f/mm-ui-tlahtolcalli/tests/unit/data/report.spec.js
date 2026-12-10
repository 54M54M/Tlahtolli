import { describe, it, expect } from 'vitest'
import { exerciseReport, reportReasons } from '@/data/app/report.js'

describe('exerciseReport', () => {
    it('opción múltiple: respuesta elegida y correcta por índice', () => {
        const ex = { id: 7, type: 'multiple-choice', question: 'Selecciona', answer: 'hola', options: ['Padiuxi', 'Guixi'], correctAnswer: 0 }
        expect(exerciseReport(ex, { selected: 1 })).toEqual({
            exerciseId: 7, exerciseType: 'multiple-choice', question: 'Selecciona', prompt: 'hola',
            options: ['Padiuxi', 'Guixi'], userAnswer: 'Guixi', correctAnswer: 'Padiuxi',
        })
    })

    it('completar: lo escrito y las respuestas aceptadas', () => {
        const ex = { type: 'fill-blank', answer: 'Nuaa ___', correctAnswer: ['xneza', 'jneza'] }
        const out = exerciseReport(ex, { text: 'xnesa' })
        expect(out.userAnswer).toBe('xnesa')
        expect(out.correctAnswer).toBe('xneza / jneza')
        expect(out.exerciseId).toBeNull()
    })

    it('fichas: arma la respuesta con los índices elegidos', () => {
        const ex = { type: 'word-bank', answer: 'Lii ya?', tiles: ['tú', 'y', 'casa'], accepted: ['y tú'] }
        const out = exerciseReport(ex, { bankSel: [1, 0] })
        expect(out.userAnswer).toBe('y tú')
        expect(out.correctAnswer).toBe('y tú')
    })

    it('sin ejercicio no truena', () => {
        expect(exerciseReport().options).toEqual([])
    })
})

describe('reportReasons', () => {
    it('el primer motivo depende de si se tomó como correcta', () => {
        expect(reportReasons(true)[0].id).toBe('no-debio-aceptarse')
        expect(reportReasons(false)[0].id).toBe('debio-aceptarse')
        expect(reportReasons(false).at(-1).id).toBe('otro')
    })
})
