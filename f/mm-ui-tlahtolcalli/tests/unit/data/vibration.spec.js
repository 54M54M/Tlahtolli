import { describe, it, expect, vi } from 'vitest'

describe('testVibration', () => {
    it('dice si el navegador aceptó o rechazó la vibración', async () => {
        navigator.vibrate = vi.fn(() => true)
        vi.resetModules()
        let { testVibration } = await import('@/data/app/feedback.js')
        expect(testVibration()).toBe('ok')
        expect(navigator.vibrate).toHaveBeenCalledWith([300])

        navigator.vibrate = vi.fn(() => false)
        expect(testVibration()).toBe('rejected')
    })

    it('sin vibración en el navegador', async () => {
        delete navigator.vibrate
        vi.resetModules()
        const { testVibration } = await import('@/data/app/feedback.js')
        expect(testVibration()).toBe('unsupported')
    })
})
