import { describe, it, expect, vi, beforeEach } from 'vitest'
import { mount, flushPromises } from '@vue/test-utils'
import { setActivePinia, createPinia } from 'pinia'

vi.mock('@/api/apiClient.js', async (orig) => {
    const mod = await orig()
    return {
        ...mod,
        tianquizApi: {
            get: vi.fn(async () => STATE),
            buy: vi.fn(async () => ({ ...STATE, tomin: 12, chimalli: 2 })),
            repaso: vi.fn(async () => STATE),
        },
        energyApi: { ...mod.energyApi, get: vi.fn(async () => ({ userId: 1, currentEnergy: 3, maxEnergy: 15, streakCount: 0, nextPointSeconds: 600 })) },
    }
})

const STATE = {
    tomin: 42, chimalli: 1, chimalliMax: 2, nextFree: '2026-12-14',
    prices: { chimalli: 30, energia1: 10, energia3: 25 },
    earnings: { leccion: 5, repasoLeccion: 2, sinErrores: 3, nivelRapido: 5 },
    goals: { 3: 10, 7: 20 }, repasoLeft: 3, repasoEnergy: 2,
}

import TominReward from '@/components/tianquiz/TominReward.vue'
import TianquizView from '@/views/tianquiz/TianquizView.vue'
import { tianquiz } from '@/data/tianquiz/tianquiz.js'
import { tianquizApi } from '@/api/apiClient.js'

const stubs = { RouterLink: { template: '<a><slot /></a>' }, Header: true }

beforeEach(() => {
    setActivePinia(createPinia())
    tianquiz.value = null
})

describe('TominReward', () => {
    it('muestra lo ganado, el desglose y el saldo', () => {
        const w = mount(TominReward, { props: { result: { earned: 8, balance: 50, items: [{ label: 'Lección terminada', amount: 5 }, { label: 'Sin errores', amount: 3 }] } } })
        expect(w.text()).toContain('+8')
        expect(w.text()).toContain('tomīn')
        expect(w.text()).toContain('Sin errores')
        expect(w.text()).toContain('En tu costal')
    })
})

describe('TianquizView', () => {
    it('carga el saldo, el chimalli y los precios; compra un chimalli', async () => {
        const w = mount(TianquizView, { global: { stubs } })
        await flushPromises()
        expect(w.text()).toContain('42 tomīn')
        expect(w.text()).toContain('1 de 2')
        expect(w.text()).toContain('Retos de racha')
        const buyChimalli = w.findAll('button').find(b => b.attributes('aria-label')?.startsWith('Comprar chimalli'))
        await buyChimalli.trigger('click')
        await flushPromises()
        expect(tianquizApi.buy).toHaveBeenCalledWith('chimalli')
        expect(w.text()).toContain('¡Listo! Tienes un chimalli más.')
    })
})
