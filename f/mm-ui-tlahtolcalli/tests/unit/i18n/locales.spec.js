import { describe, it, expect } from 'vitest'
import es from '@/i18n/locales/es.json'
import en from '@/i18n/locales/en.json'
import { backError } from '@/i18n/backErrors.js'

function flat(d, p = '') {
    return Object.entries(d).reduce((o, [k, v]) => (typeof v === 'object' ? Object.assign(o, flat(v, p + k + '.')) : Object.assign(o, { [p + k]: v })), {})
}
const ph = (s) => (s.match(/\{[^}]*\}/g) || []).sort().join(',')

describe('textos de la app (es / en)', () => {
    const fes = flat(es)
    const fen = flat(en)

    it('los dos idiomas tienen las mismas claves', () => {
        expect(Object.keys(fen).sort()).toEqual(Object.keys(fes).sort())
    })

    it('cada traducción conserva sus datos ({0}, {n}…), plurales y negritas', () => {
        for (const [k, v] of Object.entries(fes)) {
            expect(ph(fen[k]), k).toBe(ph(v))
            expect(fen[k].split('|').length, k).toBe(v.split('|').length)
            expect((fen[k].match(/<b>/g) || []).length, k).toBe((v.match(/<b>/g) || []).length)
        }
    })

    it('ningún texto vacío', () => {
        for (const [k, v] of Object.entries(fen)) expect(v.trim(), k).not.toBe('')
    })

    it('en español los errores del back salen tal cual', () => {
        expect(backError('No te alcanzan los tomīn')).toBe('No te alcanzan los tomīn')
    })
})
