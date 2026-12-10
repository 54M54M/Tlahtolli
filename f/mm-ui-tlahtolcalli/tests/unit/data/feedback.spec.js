import { describe, it, expect, vi, beforeEach } from 'vitest'
import { soundOn, vibrationOn, feedback } from '@/data/app/feedback.js'

describe('feedback (sonido y vibración)', () => {
    beforeEach(() => {
        navigator.vibrate = vi.fn()
        soundOn.value = false
    })

    it('no hace nada con todo apagado', () => {
        vibrationOn.value = false
        expect(() => feedback('success')).not.toThrow()
        expect(navigator.vibrate).not.toHaveBeenCalled()
    })

    it('sin Web Audio no truena aunque el sonido esté encendido', () => {
        soundOn.value = true
        vibrationOn.value = false
        expect(() => feedback('fail')).not.toThrow()
    })

    it('tipo desconocido no hace nada', () => {
        vibrationOn.value = true
        expect(() => feedback('otro')).not.toThrow()
    })
})
