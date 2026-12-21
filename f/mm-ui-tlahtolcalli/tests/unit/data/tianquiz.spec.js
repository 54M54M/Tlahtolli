import { describe, it, expect } from 'vitest'
import { energyTiming } from '@/data/tianquiz/energyTiming.js'
import { hourLabel, HOURS } from '@/data/account/notifyPrefs.js'
import { buildQuickReview, BADGE } from '@/data/learning/lessonPlan.js'
import { streakWeek, streakStart } from '@/data/learning/streak.js'
import { seeded } from '../helpers.js'

describe('energyTiming', () => {
    const T = 1_000_000_000_000
    it('cuenta hacia atrás desde lo que dijo el servidor', () => {
        const e = { currentEnergy: 3, maxEnergy: 15, nextPointSeconds: 600 }
        expect(energyTiming(e, T, T)).toMatchObject({ nextIn: '10:00', full: false })
        expect(energyTiming(e, T + 61_000, T).nextIn).toBe('8:59')
        // llena: 10 min + 11 puntos × 20 min = 3 h 50 min
        expect(energyTiming(e, T, T).fullIn).toBe('3 h 50 min')
    })

    it('si ya pasó el primer punto, sigue cada 20 min', () => {
        const e = { currentEnergy: 3, maxEnergy: 15, nextPointSeconds: 60 }
        expect(energyTiming(e, T + 120_000, T).nextIn).toBe('19:00')
    })

    it('llena', () => {
        expect(energyTiming({ currentEnergy: 15, maxEnergy: 15 }, T, T).full).toBe(true)
    })
})

describe('hora del recordatorio', () => {
    it('de 7 a 21 h, en formato de 12 horas', () => {
        expect(HOURS[0]).toBe(7)
        expect(HOURS[HOURS.length - 1]).toBe(21)
        expect(hourLabel(7)).toBe('7 a. m.')
        expect(hourLabel(12)).toBe('12 p. m.')
        expect(hourLabel(20)).toBe('8 p. m.')
    })
})

describe('buildQuickReview', () => {
    const SEEN = [
        { word: 'Padiuxi', translation: 'hola' },
        { word: "Cadu'yanu", translation: 'nos vemos' },
        { word: 'Guixi', translation: 'mañana' },
        { word: "Co'", translation: 'no' },
        { word: "Ya'", translation: 'sí' },
        { word: 'Xneza', translation: 'bien / bueno' },
    ]

    it('opción múltiple con palabras vistas y "Selecciona los pares" al final', () => {
        const out = buildQuickReview({ seen: SEEN, count: 4, rnd: seeded(3) })
        const choices = out.filter(e => e.type === 'multiple-choice')
        expect(choices.length).toBeGreaterThan(0)
        expect(choices.length).toBeLessThanOrEqual(4)
        expect(choices.every(e => e.badge === BADGE.REVIEW && e.options.length === 4)).toBe(true)
        expect(out[out.length - 1].type).toBe('match')
    })

    it('sin palabras vistas: nada', () => {
        expect(buildQuickReview({ seen: [] })).toEqual([])
    })
})

describe('streakWeek con chimalli', () => {
    it('el día cuidado mantiene la racha pero no suma', () => {
        const NOW = new Date(2026, 11, 2, 18, 0)   // miércoles
        // estudió lunes y hoy; el martes lo cuidó un chimalli → racha 2
        const w = streakWeek({ streak: 2, today: true, lastStudyDate: '2026-12-02' }, NOW, null, new Set(['2026-12-01']))
        expect(w.map(d => d.state)).toEqual(['missed', 'done', 'frozen', 'done', 'future', 'future', 'future'])
        expect(w[1].n).toBe(1)
        expect(w[2].n).toBeNull()
        expect(w[3].n).toBe(2)
    })

    it('3 días y ayer cuidado: sigue en 3 y hoy pendiente', () => {
        const NOW = new Date(2026, 11, 2, 18, 0)   // miércoles
        const w = streakWeek({ streak: 3, today: false, lastStudyDate: '2026-12-01' }, NOW, null, new Set(['2026-12-01']))
        expect(w.map(d => d.state)).toEqual(['done', 'done', 'frozen', 'pending', 'future', 'future', 'future'])
        expect(w[1].n).toBe(3)
        expect(streakStart({ streak: 3, lastStudyDate: '2026-12-01' }, new Set(['2026-12-01']))).toEqual(new Date(2026, 10, 28))
    })

    it('racha apagada: los días cuidados se quedan con el escudo gris', () => {
        const NOW = new Date(2026, 11, 19, 9, 0)   // sábado
        const studied = new Set(['2026-12-13', '2026-12-14', '2026-12-15'])
        const w = streakWeek({ streak: 0, today: false, lastStudyDate: '2026-12-17' }, NOW, studied, new Set(['2026-12-16', '2026-12-17']))
        expect(w.map(d => d.state)).toEqual(['off', 'off', 'off', 'frozenOff', 'frozenOff', 'missed', 'pending'])
        expect(w[3].n).toBeNull()
    })
})
