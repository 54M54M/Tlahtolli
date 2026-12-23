// Cambio de base en curso (DatabaseAutoSwitchJob): las escrituras no se mandan y cuentan como sin conexión
import { describe, it, expect, beforeEach, vi } from 'vitest'
import { setActivePinia, createPinia } from 'pinia'
import { switching, maintenance } from '../../../src/offline/status.js'

describe('cambio de base en curso', () => {
    beforeEach(() => {
        setActivePinia(createPinia())
        switching.value = false
        maintenance.value = false
        vi.restoreAllMocks()
    })

    it('un 503 con switching activa el estado y la escritura cuenta como sin conexión', async () => {
        vi.stubGlobal('fetch', vi.fn(async () => new Response(JSON.stringify({ error: 'maintenance', maintenance: true, switching: true }), { status: 503 })))
        const { profilesApi } = await import('../../../src/api/apiClient.js')
        const err = await profilesApi.follow('alguien').catch(e => e)
        expect(switching.value).toBe(true)
        expect(maintenance.value).toBe(false)   // la app sigue: no es la pantalla de mantenimiento
        expect(err?.offline).toBe(true)
    })

    it('mientras dura, las escrituras ni siquiera se mandan', async () => {
        switching.value = true
        const f = vi.fn()
        vi.stubGlobal('fetch', f)
        const { profilesApi } = await import('../../../src/api/apiClient.js')
        const err = await profilesApi.follow('alguien').catch(e => e)
        expect(f).not.toHaveBeenCalled()
        expect(err?.switching).toBe(true)
    })
})
