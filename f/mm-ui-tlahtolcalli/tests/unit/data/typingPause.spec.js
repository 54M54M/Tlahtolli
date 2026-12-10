import { describe, it, expect, beforeEach, vi, afterEach } from 'vitest'
import { pauseTyping, typingPaused, isTypingExercise, TYPING_PAUSE_MIN } from '@/data/learning/typingPause.js'

describe('«No puedo escribir ahora»', () => {
    beforeEach(() => { localStorage.clear(); vi.useFakeTimers() })
    afterEach(() => vi.useRealTimers())

    it('sin pausa, los de escribir se muestran', () => {
        expect(typingPaused()).toBe(false)
    })

    it('la pausa dura 15 minutos', () => {
        pauseTyping()
        expect(typingPaused()).toBe(true)
        vi.advanceTimersByTime((TYPING_PAUSE_MIN - 1) * 60_000)
        expect(typingPaused()).toBe(true)
        vi.advanceTimersByTime(2 * 60_000)
        expect(typingPaused()).toBe(false)
    })

    it('solo cuenta como «de escribir» completar la frase', () => {
        expect(isTypingExercise({ type: 'fill-blank' })).toBe(true)
        expect(isTypingExercise({ type: 'multiple-choice' })).toBe(false)
        expect(isTypingExercise({ type: 'word-bank' })).toBe(false)
        expect(isTypingExercise(undefined)).toBe(false)
    })
})
