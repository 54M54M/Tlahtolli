import { describe, it, expect } from 'vitest'
import { ago, endsIn, feedText, isEmpty, medal, streakToday, what } from '@/data/social/novedades.js'

const NOW = Date.parse('2026-12-12T16:00:00Z')

describe('textos de Novedades', () => {
    it('medallas para los tres primeros', () => {
        expect([1, 2, 3, 4].map(medal)).toEqual(['🥇', '🥈', '🥉', '4'])
    })

    it('hace cuánto', () => {
        expect(ago('2026-12-12T15:59:40Z', NOW)).toBe('ahora')
        expect(ago('2026-12-12T15:40:00Z', NOW)).toBe('hace 20 min')
        expect(ago('2026-12-12T14:00:00Z', NOW)).toBe('hace 2 h')
        expect(ago('2026-12-11T10:00:00Z', NOW)).toBe('ayer')
        expect(ago('2026-12-09T10:00:00Z', NOW)).toBe('hace 3 d')
        expect(ago('no', NOW)).toBe('')
    })

    it('cuánto falta para el lunes', () => {
        expect(endsIn('2026-12-14T21:00:00Z', NOW)).toBe('Termina en 2 d 5 h')
        expect(endsIn('2026-12-12T19:30:00Z', NOW)).toBe('Termina en 3 h')
        expect(endsIn('2026-12-12T16:10:00Z', NOW)).toBe('Termina en 10 min')
    })

    it('qué hizo cada amigo', () => {
        expect(what({ kind: 'level', value: 6 })).toBe('subió al nivel 6')
        expect(what({ kind: 'streak', value: 30 })).toBe('cumplió una racha de 30 días 🔥')
        expect(what({ kind: 'achievement', label: '📚 Vocabulario Básico' })).toBe('desbloqueó «Vocabulario Básico» 📚')
        expect(what({ kind: 'achievement', label: 'Sin ícono' })).toBe('desbloqueó «Sin ícono»')
        expect(what({ kind: 'podium', value: 2 })).toBe('quedó en 2.º lugar de su tabla de la semana 🥈')
        expect(what({ kind: 'podium', value: 1 })).toBe('quedó en 1.er lugar de su tabla de la semana 🥇')
        expect(what({ kind: 'first_lesson', value: 2, language: 'Tének' })).toBe('terminó su primera lección de Tének')
        expect(what({ kind: 'perfect', value: 2, label: 'Saludos', language: 'Tének' })).toBe('sacó un perfecto en «Saludos» de Tének')
    })

    it('choques, seguidores y novedades', () => {
        expect(feedText({ type: 'follow' })).toBe('empezó a seguirte')
        expect(feedText({ type: 'highfive', kind: 'level', value: 4 })).toBe('te chocó la mano 🙌 por subir al nivel 4')
        expect(feedText({ type: 'event', kind: 'level', value: 2 })).toBe('subió al nivel 2')
        expect(feedText({ type: 'highfive', kind: 'podium', value: 3 })).toBe('te chocó la mano 🙌 por tu 3.er lugar de la semana')
        expect(feedText({ type: 'highfive', kind: 'perfect', label: 'Saludos' })).toBe('te chocó la mano 🙌 por tu perfecto en «Saludos»')
    })

    it('estado de hoy de una racha con amigo', () => {
        expect(streakToday({ status: 'active', meToday: true, friendToday: true })).toEqual({ text: 'Hoy ya estudiaron los dos', done: true })
        expect(streakToday({ status: 'active', meToday: true, friendToday: false }).text).toBe('Hoy: ✓ tú · falta tu amigo')
        expect(streakToday({ status: 'pending', mine: true }).text).toBe('Esperando a que acepte')
    })

    it('vacía sin amigos ni pendientes', () => {
        expect(isEmpty({ friends: 0, requests: [], invites: [], streaks: [], feed: [] })).toBe(true)
        expect(isEmpty({ friends: 0, requests: [{ username: 'a' }], invites: [], streaks: [], feed: [] })).toBe(false)
        expect(isEmpty({ friends: 2, requests: [], invites: [], streaks: [], feed: [] })).toBe(false)
    })
})
