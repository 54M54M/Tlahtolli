import { describe, it, expect } from 'vitest'
import es from '@/i18n/locales/es.json'
import { streakWeek, streakGoal, projectStreak, streakSnapshot, streakMessage, streakButtonText } from '../../../src/data/learning/streak.js'

// Miércoles 2 dic 2026
const NOW = new Date(2026, 11, 2, 18, 0)

describe('streakWeek', () => {
    it('marca la racha con número y hoy pendiente en gris', () => {
        const w = streakWeek({ streak: 2, today: false, lastStudyDate: '2026-12-01' }, NOW)
        expect(w.map((d) => d.state)).toEqual(['missed', 'done', 'done', 'pending', 'future', 'future', 'future'])
        expect(w[1].n).toBe(1)
        expect(w[2].n).toBe(2)
        expect(w[3].isToday).toBe(true)
    })

    it('hoy encendido al estudiar', () => {
        const w = streakWeek({ streak: 4, today: true, lastStudyDate: '2026-12-02' }, NOW)
        expect(w[3]).toMatchObject({ state: 'done', n: 4 })
        expect(w[0]).toMatchObject({ state: 'done', n: 1 })
    })

    it('días estudiados de una racha apagada: fuego gris', () => {
        const studied = new Set(['2026-11-29', '2026-11-30'])
        const w = streakWeek({ streak: 0, today: false, lastStudyDate: '2026-11-30' }, NOW, studied)
        expect(w.map((d) => d.state)).toEqual(['off', 'off', 'missed', 'pending', 'future', 'future', 'future'])
        expect(w[0].n).toBeNull()
    })

    it('sin racha: todo vacío y hoy pendiente', () => {
        const w = streakWeek({ streak: 0, today: false, lastStudyDate: null }, NOW)
        expect(w.filter((d) => d.state === 'done')).toHaveLength(0)
        expect(w[3].state).toBe('pending')
    })
})

describe('streakGoal', () => {
    it.each([[0, 0, 3], [3, 3, 7], [8, 7, 14], [365, 365, 500], [1200, 1000, 2000]])('%i días → reto %i a %i', (n, prev, next) => {
        expect(streakGoal(n)).toMatchObject({ prev, next })
    })
})

describe('final de la lección', () => {
    it('proyecta la racha sin conexión', () => {
        const before = streakSnapshot({ streak: 5, studiedToday: false, lastStudyDate: '2026-12-01' })
        expect(projectStreak(before, NOW)).toEqual({ streak: 6, today: true, lastStudyDate: '2026-12-02' })
        expect(projectStreak({ streak: 0, today: false, lastStudyDate: null }, NOW).streak).toBe(1)
        expect(projectStreak({ streak: 6, today: true, lastStudyDate: '2026-12-02' }, NOW).streak).toBe(6)
    })

    it('mensajes y botón', () => {
        const before = { streak: 6, today: false }
        expect(streakMessage({ lit: true, before, after: { streak: 7 } })).toContain('7 días')
        expect(streakMessage({ lit: true, before: { streak: 49 }, after: { streak: 50 } })).toContain('fuego rojo')
        const done = [1, 2, 3, 4].map((i) => es.js.streak['cumplido' + i])
        expect(done).toContain(streakMessage({ lit: false, before: { streak: 7 }, after: { streak: 7 } }))
        expect(streakButtonText({ lit: true, after: { streak: 2 } })).toMatch(/^¡.+!$/)
    })
})
