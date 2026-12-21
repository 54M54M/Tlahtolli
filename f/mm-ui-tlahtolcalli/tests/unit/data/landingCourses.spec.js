import { describe, it, expect, beforeEach } from 'vitest'
import { groupByFamily, fallbackCourses } from '@/data/app/landingCourses.js'
import { setPendingCourse, hasPendingCourse, takePendingCourse } from '@/data/app/pendingCourse.js'

const C = [
    { code: 'nhn', name: 'Náhuatl central', family: 'uto-aztec', familyName: 'Yuto-nahua', variant: null },
    { code: 'hus', name: 'Tének', family: 'maya', familyName: 'Maya', variant: 'San Luis Potosí' },
    { code: 'yua', name: 'Maya yucateco', family: 'maya', familyName: 'Maya', variant: 'Península de Yucatán' },
    { code: 'zai', name: 'Diidxazá', family: 'otomangue', familyName: 'Oto-mangue', variant: 'Istmo' },
]

describe('cursos de la portada', () => {
    it('agrupa por familia en el orden en que llegan', () => {
        const g = groupByFamily(C)
        expect(g.map(x => x.name)).toEqual(['Yuto-nahua', 'Maya', 'Oto-mangue'])
        expect(g[1].items.map(c => c.code)).toEqual(['hus', 'yua'])
    })

    it('busca sin acentos por nombre, código, variante o familia', () => {
        expect(groupByFamily(C, 'tenek').flatMap(g => g.items).map(c => c.code)).toEqual(['hus'])
        expect(groupByFamily(C, 'YUA').flatMap(g => g.items).map(c => c.code)).toEqual(['yua'])
        expect(groupByFamily(C, 'peninsula').flatMap(g => g.items).map(c => c.code)).toEqual(['yua'])
        expect(groupByFamily(C, 'mangue').flatMap(g => g.items).map(c => c.code)).toEqual(['zai'])
        expect(groupByFamily(C, 'mixe')).toEqual([])
    })

    it('hay cursos de respaldo con sus conteos', () => {
        const f = fallbackCourses()
        expect(f.map(c => c.code)).toEqual(['nhn', 'hus', 'yua'])
        expect(f.every(c => c.levels && c.words && c.description)).toBe(true)
    })
})

describe('curso elegido en la portada', () => {
    beforeEach(() => sessionStorage.clear())

    it('se toma una sola vez', () => {
        setPendingCourse('HUS')
        expect(hasPendingCourse()).toBe(true)
        expect(takePendingCourse()).toBe('hus')
        expect(hasPendingCourse()).toBe(false)
        expect(takePendingCourse()).toBeNull()
    })

    it('vence a los 30 minutos', () => {
        sessionStorage.setItem('tl-curso-pendiente', JSON.stringify({ code: 'nhn', at: Date.now() - 31 * 60 * 1000 }))
        expect(hasPendingCourse()).toBe(false)
    })
})
