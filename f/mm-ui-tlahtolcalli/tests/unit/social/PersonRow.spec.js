import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import PersonRow from '@/components/social/PersonRow.vue'

const row = (person, suggestion = true) => mount(PersonRow, {
    props: { person: { username: 'nftl', level: 3, relation: 'none', followsMe: false, isPublic: true, ...person }, suggestion },
    global: { stubs: { RouterLink: { template: '<a><slot /></a>' }, UserAvatar: true } },
})

describe('PersonRow', () => {
    it('«Te sigue» tiene prioridad', () => {
        expect(row({ followsMe: true, mutual: 4 }).text()).toContain('Te sigue')
    })

    it('amigos en común en singular y plural', () => {
        expect(row({ mutual: 1 }).text()).toContain('Lo sigue 1 de tus amigos')
        expect(row({ mutual: 3 }).text()).toContain('Lo siguen 3 de tus amigos')
    })

    it('sin amigos en común: mismo idioma', () => {
        expect(row({ mutual: 0 }).text()).toContain('Estudia tu mismo idioma')
    })

    it('en la búsqueda muestra el nivel', () => {
        expect(row({}, false).text()).toContain('Nivel 3')
    })

    it('perfil privado: el botón dice «Solicitar»', () => {
        expect(row({ isPublic: false }).text()).toContain('Solicitar')
    })

    it('si ya lo sigue no hay botón', () => {
        const w = row({ relation: 'accepted' })
        expect(w.find('button').exists()).toBe(false)
        expect(w.text()).toContain('Siguiendo')
    })
})
