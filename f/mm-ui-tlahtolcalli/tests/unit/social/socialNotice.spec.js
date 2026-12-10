import { describe, it, expect, vi, beforeEach } from 'vitest'

const api = vi.hoisted(() => ({ notice: vi.fn(), noticeSeen: vi.fn() }))
vi.mock('@/api/apiClient.js', () => ({ profilesApi: api }))

import { notice, hasNotice, refreshNotice, markNoticeSeen, stopNotice } from '@/data/social/socialNotice.js'

describe('puntito rojo de Amigos', () => {
    beforeEach(() => {
        stopNotice()
        api.notice.mockReset()
        api.noticeSeen.mockReset()
    })

    it('se enciende con solicitudes o seguidores nuevos', async () => {
        api.notice.mockResolvedValue({ requests: 1, newFollowers: 2, total: 3 })
        await refreshNotice()
        expect(hasNotice.value).toBe(true)
        expect(notice.value.total).toBe(3)
    })

    it('al abrir Amigos se apaga y avisa al servidor', async () => {
        api.notice.mockResolvedValue({ requests: 0, newFollowers: 1, total: 1 })
        await refreshNotice()
        await markNoticeSeen()
        expect(hasNotice.value).toBe(false)
        expect(api.noticeSeen).toHaveBeenCalledTimes(1)
    })

    it('sin novedades no llama al servidor', async () => {
        await markNoticeSeen()
        expect(api.noticeSeen).not.toHaveBeenCalled()
    })

    it('sin conexión se queda como estaba', async () => {
        api.notice.mockResolvedValueOnce({ requests: 1, newFollowers: 0, total: 1 })
        await refreshNotice()
        api.notice.mockRejectedValueOnce(new Error('Sin conexión'))
        await refreshNotice()
        expect(notice.value.total).toBe(1)
    })
})
