import { describe, it, expect } from 'vitest'
import { segmentPrompt, wholeMatch, wordMatch, answerOf } from '@/data/learning/promptHints.js'

const vocab = [
    { word: "Xi nuu xou'?", translation: '¿cómo estás?', pronunciation: "xi nuu xou'", breakdown: 'xi = qué' },
    { word: "Xi modo nuulu'?", translation: '¿cómo estás? (forma común)', pronunciation: "xi mo-do nuu-lu'", breakdown: 'xi modo = cómo' },
    { word: 'Xi tal xa?', translation: '¿cómo estás? (otra forma)', pronunciation: 'xi tal xa', breakdown: 'xi = qué; tal' },
    { word: "Xi modo runi' sentirlu la?", translation: '¿cómo te sientes? (forma común)', pronunciation: 'x' },
    { word: 'Xneza', translation: 'bien', pronunciation: 'xne-za' },
    { word: 'Galán', translation: 'bien (forma común)', pronunciation: 'ga-lán' },
    { word: 'Lii', translation: 'tú', pronunciation: 'lii' },
]

describe('pistas de la burbuja', () => {
    it('la frase completa con la forma que pide la nota', () => {
        expect(wholeMatch('¿Cómo estás?', vocab, 'forma común').word).toBe("Xi modo nuulu'?")
        expect(wholeMatch('¿cómo estás?', vocab, 'otra forma').word).toBe('Xi tal xa?')
        expect(wholeMatch('¿Cómo estás?', vocab, '').word).toBe("Xi nuu xou'?")
    })

    it('un solo segmento para la frase completa', () => {
        const segs = segmentPrompt('¿Cómo estás?', vocab, 'forma común')
        expect(segs).toHaveLength(1)
        expect(segs[0].item.pronunciation).toBe("xi mo-do nuu-lu'")
    })

    it('frase en el idioma', () => {
        expect(wholeMatch("Xi modo nuulu'?", vocab).translation).toBe('¿cómo estás? (forma común)')
    })

    it('palabra por palabra solo con coincidencias exactas', () => {
        expect(wordMatch('¿cómo', vocab)).toBe(null)
        expect(wordMatch('estás', vocab)).toBe(null)
        expect(wordMatch('Lii', vocab).translation).toBe('tú')
        const segs = segmentPrompt('¿Y tú, cómo estás?', vocab)
        expect(segs.filter((s) => s.item).map((s) => s.text)).toEqual(['tú'])
    })

    it('«bien» con nota elige la forma', () => {
        expect(wholeMatch('bien', vocab, 'forma común').word).toBe('Galán')
        expect(wholeMatch('bien', vocab).word).toBe('Xneza')
    })

    it('sin nota, la respuesta del ejercicio elige la forma', () => {
        expect(wholeMatch('¿Cómo estás?', vocab, '', "Xi modo nuulu'?").word).toBe("Xi modo nuulu'?")
        expect(wholeMatch('¿Cómo estás?', vocab, '', 'Xi tal xa?').word).toBe('Xi tal xa?')
        expect(wholeMatch('¿Cómo estás?', vocab, 'forma común', 'Xi tal xa').word).toBe('Xi tal xa?')
        expect(segmentPrompt('¿Cómo estás?', vocab, '', 'Xi tal xa?')[0].item.pronunciation).toBe('xi tal xa')
    })

    it('respuesta del ejercicio según su tipo', () => {
        expect(answerOf({ options: ['a', 'Xi tal xa?'], correctAnswer: 1 })).toBe('Xi tal xa?')
        expect(answerOf({ accepted: ["Xi nuu xou'?"] })).toBe("Xi nuu xou'?")
        expect(answerOf({ correctAnswer: ['ya', "Xi modo nuulu'? Galán, lii ya?"] })).toBe("Xi modo nuulu'? Galán, lii ya?")
        expect(answerOf(null)).toBe('')
    })
})
