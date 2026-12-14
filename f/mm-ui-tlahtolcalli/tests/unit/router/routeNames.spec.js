import { describe, it, expect, vi } from 'vitest'

vi.mock('@/stores/auth', () => ({ useAuthStore: () => ({ isAuthenticated: false }) }))

describe('rutas', () => {
    it('no hay dos rutas con el mismo nombre (si no, Vue Router borra la primera: /novedades daba 404)', async () => {
        const { default: router } = await import('@/router/index.js')
        const names = router.getRoutes().map((r) => r.name).filter(Boolean)
        expect(new Set(names).size).toBe(names.length)
        expect(router.resolve('/novedades').name).toBe('Novedades')
        expect(router.resolve('/app/novedades').name).toBe('NovedadesAmigos')
    })
})
