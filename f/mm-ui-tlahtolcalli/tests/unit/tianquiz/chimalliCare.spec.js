import { describe, it, expect, vi, beforeEach } from 'vitest'

const api = vi.hoisted(() => ({ care: vi.fn(), careSeen: vi.fn() }))
vi.mock('@/api/apiClient.js', () => ({ tianquizApi: api }))

import { care, careText, checkCare, markCareSeen, resetCare } from '@/data/tianquiz/chimalliCare.js'

describe('«Tu chimalli cuidó tu racha»', () => {
    beforeEach(() => { resetCare(); api.care.mockReset(); api.careSeen.mockReset() })

    it('se muestra si hay días cuidados sin ver, una vez por sesión', async () => {
        api.care.mockResolvedValue({ days: ['2026-12-11'], streak: 12, chimalli: 1, chimalliMax: 2 })
        expect(await checkCare()).toBe(true)
        expect(care.value.streak).toBe(12)
        expect(await checkCare()).toBe(false)
        expect(api.care).toHaveBeenCalledTimes(1)
    })

    it('sin días cuidados no se muestra', async () => {
        api.care.mockResolvedValue({ days: [] })
        expect(await checkCare()).toBe(false)
    })

    it('sin conexión se vuelve a revisar', async () => {
        api.care.mockRejectedValueOnce(new Error('x'))
        expect(await checkCare()).toBe(false)
        api.care.mockResolvedValueOnce({ days: ['2026-12-11'] })
        expect(await checkCare()).toBe(true)
    })

    it('al continuar se marca como visto', async () => {
        api.care.mockResolvedValue({ days: ['2026-12-11'] })
        await checkCare()
        await markCareSeen()
        expect(care.value).toBe(null)
        expect(api.careSeen).toHaveBeenCalledTimes(1)
    })

    it('texto de los días', () => {
        const today = new Date(2026, 11, 12)
        expect(careText(['2026-12-11'], today)).toBe('Ayer no estudiaste')
        expect(careText(['2026-12-09'], today)).toBe('Un día no estudiaste')
        expect(careText(['2026-12-10', '2026-12-11'], today)).toBe('No estudiaste 2 días')
    })
})
