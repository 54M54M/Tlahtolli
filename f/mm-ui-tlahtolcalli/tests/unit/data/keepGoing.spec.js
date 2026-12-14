import { describe, it, expect } from 'vitest'
import { nextMissStreak, keepGoingStep, pendingRetries, startCorrectionRound, cheerMessage, CHEERS } from '@/data/learning/keepGoing.js'

describe('keepGoing', () => {
    it('cuenta los errores seguidos y vuelve a 0 al acertar', () => {
        expect(nextMissStreak(0, false)).toBe(1)
        expect(nextMissStreak(2, false)).toBe(3)
        expect(nextMissStreak(3, true)).toBe(0)
    })

    it('2 errores seguidos: ánimo (si los mensajes de motivación están encendidos)', () => {
        expect(keepGoingStep(2)).toBe('cheer')
        expect(keepGoingStep(2, { cheer: false })).toBeNull()
        expect(keepGoingStep(1)).toBeNull()
    })

    it('3 o más: ronda de corrección, solo si hay fallados pendientes y no está ya en la ronda', () => {
        expect(keepGoingStep(3, { pendingRetries: 2 })).toBe('correct')
        expect(keepGoingStep(4, { pendingRetries: 1, cheer: false })).toBe('correct')
        expect(keepGoingStep(3, { pendingRetries: 0 })).toBeNull()
        expect(keepGoingStep(3, { pendingRetries: 2, correcting: true })).toBeNull()
    })

    it('en el último ejercicio no interrumpe', () => {
        expect(keepGoingStep(2, { remaining: false })).toBeNull()
        expect(keepGoingStep(3, { pendingRetries: 1, remaining: false })).toBeNull()
    })

    it('la ronda de corrección adelanta los fallados y los marca gratis', () => {
        const list = [{ id: 'a' }, { id: 'b' }, { id: 'c' }, { id: 'd' }, { id: 'a2', isRetry: true }, { id: 'b2', isRetry: true }]
        expect(pendingRetries(list, 1)).toBe(2)
        const out = startCorrectionRound(list, 1)
        expect(out.map(e => e.id)).toEqual(['a', 'b', 'a2', 'b2', 'c', 'd'])
        expect(out.filter(e => e.freeRound).map(e => e.id)).toEqual(['a2', 'b2'])
        expect(list[4].freeRound).toBeUndefined()   // no cambia la original
    })

    it('mensaje de ánimo de la lista', () => {
        expect(CHEERS).toContain(cheerMessage(() => 0))
    })
})
