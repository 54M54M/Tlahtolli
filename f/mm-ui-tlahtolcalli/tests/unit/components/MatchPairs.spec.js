import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { mount } from '@vue/test-utils'
import MatchPairs from '@/components/lesson/MatchPairs.vue'

const pairs = [
    { word: 'Padiuxi', meaning: 'hola' },
    { word: 'Guixi', meaning: 'mañana' },
]

function find(wrapper, text) {
    return wrapper.findAll('button').find(b => b.text() === text)
}

describe('MatchPairs', () => {
    beforeEach(() => vi.useFakeTimers())
    afterEach(() => vi.useRealTimers())

    it('pinta las dos columnas fila por fila', () => {
        const w = mount(MatchPairs, { props: { pairs, left: [0, 1], right: [1, 0] } })
        expect(w.findAll('button').map(b => b.text())).toEqual(['Padiuxi', 'mañana', 'Guixi', 'hola'])
    })

    it('cuenta los errores y emite "done" al completar todas las parejas', async () => {
        const w = mount(MatchPairs, { props: { pairs, left: [0, 1], right: [0, 1] } })

        await find(w, 'Padiuxi').trigger('click')
        await find(w, 'mañana').trigger('click')   // error
        vi.advanceTimersByTime(600)

        await find(w, 'Padiuxi').trigger('click')
        await find(w, 'hola').trigger('click')
        vi.advanceTimersByTime(400)
        await find(w, 'Guixi').trigger('click')
        await find(w, 'mañana').trigger('click')
        vi.advanceTimersByTime(400)

        expect(w.emitted('done')).toEqual([[1]])
        expect(w.emitted('miss')).toHaveLength(1)   // cada error avisa al instante (baja la energía)
        expect(find(w, 'Padiuxi').attributes('disabled')).toBeDefined()
    })
})
