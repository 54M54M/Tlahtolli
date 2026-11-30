import { describe, it, expect, vi, afterEach } from 'vitest'
import { leaveTo } from '@/router/leave.js'

const router = () => ({
    back: vi.fn(),
    replace: vi.fn(),
    resolve: path => ({ fullPath: path }),
})

describe('leaveTo', () => {
    afterEach(() => window.history.replaceState(null, ''))

    it('si se llegó desde el destino, regresa en el historial', () => {
        window.history.replaceState({ back: '/app/nivel/3' }, '')
        const r = router()
        leaveTo(r, '/app/nivel/3')
        expect(r.back).toHaveBeenCalledOnce()
        expect(r.replace).not.toHaveBeenCalled()
    })

    it('si no, reemplaza la lección por el destino', () => {
        window.history.replaceState({ back: '/app' }, '')
        const r = router()
        leaveTo(r, '/app/nivel/3')
        expect(r.replace).toHaveBeenCalledWith('/app/nivel/3')
        expect(r.back).not.toHaveBeenCalled()
    })
})
