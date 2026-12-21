import { describe, it, expect } from 'vitest'
import es from '@/i18n/locales/es.json'
import en from '@/i18n/locales/en.json'
import pt from '@/i18n/locales/pt.json'
import { backError } from '@/i18n/backErrors.js'
import { baseCompile } from '@intlify/message-compiler'

function flat(d, p = '') {
    return Object.entries(d).reduce((o, [k, v]) => (typeof v === 'object' ? Object.assign(o, flat(v, p + k + '.')) : Object.assign(o, { [p + k]: v })), {})
}
const ph = (s) => (s.match(/\{[^}]*\}/g) || []).sort().join(',')

describe('textos de la app (es / en / pt)', () => {
    const fes = flat(es)
    const fen = flat(en)
    const fpt = flat(pt)

    it('los tres idiomas tienen las mismas claves', () => {
        expect(Object.keys(fen).sort()).toEqual(Object.keys(fes).sort())
        expect(Object.keys(fpt).sort()).toEqual(Object.keys(fes).sort())
    })

    it('cada traducción conserva sus datos ({0}, {n}…), plurales y negritas', () => {
        for (const tr of [fen, fpt]) {
            for (const [k, v] of Object.entries(fes)) {
                expect(ph(tr[k]), k).toBe(ph(v))
                expect(tr[k].split('|').length, k).toBe(v.split('|').length)
                expect((tr[k].match(/<b>/g) || []).length, k).toBe((v.match(/<b>/g) || []).length)
            }
        }
    })

    // vue-i18n trata «@», «|», «{» y «}» como sintaxis: un «@» suelto (correo@ejemplo.com) rompe la vista entera
    // en tiempo de ejecución con «Invalid linked format». Se escribe {'@'}.
    it('todos los textos se pueden compilar (sin «@» suelto)', () => {
        for (const [name, f] of [['es', fes], ['en', fen], ['pt', fpt]]) {
            for (const [k, v] of Object.entries(f)) {
                const errors = []
                baseCompile(v, { onError: (e) => errors.push(e.message) })
                expect(errors, `${name}: ${k} → ${v}`).toEqual([])
            }
        }
    })

    it('ningún texto vacío', () => {
        for (const f of [fen, fpt]) for (const [k, v] of Object.entries(f)) expect(v.trim(), k).not.toBe('')
    })

    it('en español los errores del back salen tal cual', () => {
        expect(backError('No te alcanzan los tomīn')).toBe('No te alcanzan los tomīn')
    })
})
