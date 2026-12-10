import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import FeedbackModal from '@/components/lesson/FeedbackModal.vue'

const mountModal = (props = {}) => mount(FeedbackModal, {
    props: { show: true, title: '¡Correcto!', message: 'Padiuxi: hola', isCorrect: true, ...props },
    global: { stubs: { ReportModal: true } },
})

describe('FeedbackModal', () => {
    it('no se pinta si show es false', () => {
        expect(mountModal({ show: false }).html()).toBe('<!--v-if-->')
    })

    it('la bandera solo aparece con datos del ejercicio', () => {
        expect(mountModal().find('[aria-label="Reportar un problema"]').exists()).toBe(false)
        expect(mountModal({ reportContext: { exerciseType: 'match' } }).find('[aria-label="Reportar un problema"]').exists()).toBe(true)
    })

    it('"Entendido" emite continue, salvo con el reporte abierto', async () => {
        const w = mountModal({ reportContext: {} })
        const ok = w.findAll('button').find(b => b.text() === 'Entendido')
        await ok.trigger('click')
        expect(w.emitted('continue')).toHaveLength(1)

        await w.find('[aria-label="Reportar un problema"]').trigger('click')
        await ok.trigger('click')
        expect(w.emitted('continue')).toHaveLength(1)
    })
})
