import { describe, it, expect } from 'vitest'
import { fold, breakdownParts, searchDictionary } from '../../../src/data/learning/dictionary.js'

const entries = [
    { word: 'Kēn tinemi?', translation: '¿cómo estás?', level: 1 },
    { word: "Ja'", translation: 'agua', level: 1 },
    { word: 'Mostla', translation: 'mañana', level: 2 },
]

describe('diccionario', () => {
    it('busca sin mayúsculas, acentos, macrones ni saltillos', () => {
        expect(fold("Kēn")).toBe('ken')
        expect(fold("Ja'")).toBe('ja')
        expect(searchDictionary(entries, { text: 'ken' }).map(e => e.word)).toEqual(['Kēn tinemi?'])
        expect(searchDictionary(entries, { text: 'como estas' }).length).toBe(1)
        expect(searchDictionary(entries, { text: 'ja' }).map(e => e.word)).toEqual(["Ja'"])
    })

    it('filtra por nivel', () => {
        expect(searchDictionary(entries, { level: 2 }).map(e => e.word)).toEqual(['Mostla'])
        expect(searchDictionary(entries, {}).length).toBe(3)
    })

    it('separa el desglose en renglones', () => {
        expect(breakdownParts('kwalli = bien; ni- = yo')).toEqual([['kwalli', 'bien'], ['ni-', 'yo']])
        expect(breakdownParts('')).toEqual([])
    })
})
