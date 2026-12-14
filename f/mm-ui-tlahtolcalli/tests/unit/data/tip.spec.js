import { describe, it, expect } from 'vitest'
import { answerText, correctText, meaningOf, diffParts, buildTip, insertTips, MAX_TIPS } from '@/data/learning/tip.js'

const VOCAB = [
    { word: 'ndaalu', translation: 'tu presencia' },
    { word: 'ndaatu', translation: 'su presencia (de ustedes)' },
    { word: 'Padiuxi', translation: 'hola' },
]
const MC = { type: 'multiple-choice', question: '¿Cómo se dice?', answer: 'tu presencia', options: ['ndaatu', 'ndaalu', 'Padiuxi', 'xa'], correctAnswer: 1,
    explanation: 'ndaalu = tu presencia (ndaa = parte; -lu = tu)' }

describe('Un consejo', () => {
    it('toma lo que respondió según el tipo de ejercicio', () => {
        expect(answerText(MC, { selected: 0 })).toBe('ndaatu')
        expect(answerText({ type: 'fill-blank' }, { text: ' xa ' })).toBe('xa')
        expect(answerText({ type: 'word-bank' }, { tiles: ['Padiuxi', 'Na'] })).toBe('Padiuxi Na')
        expect(answerText({ type: 'match' })).toBe('')
        expect(correctText(MC)).toBe('ndaalu')
    })

    it('significado en los dos sentidos', () => {
        expect(meaningOf('ndaatu', VOCAB)).toBe('su presencia (de ustedes)')
        expect(meaningOf('hola', VOCAB)).toBe('Padiuxi')
        expect(meaningOf('nada', VOCAB)).toBe('')
    })

    it('marca lo que cambia: el final, el inicio o nada', () => {
        expect(diffParts('ndaalu', 'ndaatu')).toEqual({ same: 'ndaa', a: 'lu', b: 'tu', where: 'end' })
        expect(diffParts('xhiiñe', 'xhiiñilu').where).toBe('end')
        expect(diffParts('benda', 'xhenda').where).toBe('start')
        expect(diffParts('Padiuxi', 'xa').where).toBeNull()
    })

    it('arma el consejo con la correcta, la elegida y 2 opciones', () => {
        const tip = buildTip({ ...MC, chosen: 'ndaatu' }, VOCAB, () => 0.9)
        expect(tip.intro).toMatch(/cambia el final/)
        expect(tip.correct).toEqual({ text: 'ndaalu', meaning: 'tu presencia', note: MC.explanation })
        expect(tip.chosen.meaning).toBe('su presencia (de ustedes)')
        expect(tip.prompt).toBe('tu presencia')
        expect(tip.options).toEqual(['ndaatu', 'ndaalu'])
        expect(tip.correctIndex).toBe(1)
    })

    it('sin respuesta, con la misma, en pares o sin datos: no hay consejo', () => {
        expect(buildTip({ ...MC, chosen: '' }, VOCAB)).toBeNull()
        expect(buildTip({ ...MC, chosen: 'NDAALU' }, VOCAB)).toBeNull()
        expect(buildTip({ type: 'match', chosen: 'x' }, VOCAB)).toBeNull()
        expect(buildTip({ type: 'fill-blank', correctAnswer: 'abc', chosen: 'xyz' }, [])).toBeNull()
    })

    it('inserta el consejo antes de cada fallado de la ronda', () => {
        const list = [{ id: 'a' }, { ...MC, chosen: 'ndaatu', freeRound: true, isRetry: true }, { id: 'c', type: 'match', freeRound: true }, { id: 'd' }]
        const out = insertTips(list, 0, VOCAB)
        expect(out.map(e => e.type === 'tip' ? 'tip' : (e.id || 'mc'))).toEqual(['a', 'tip', 'mc', 'c', 'd'])
        expect(out[1]).toMatchObject({ freeRound: true, isRetry: true, question: 'Un consejo' })
    })

    it('máximo 3 consejos por lección (cuenta los que ya salieron)', () => {
        const failed = (n) => Array.from({ length: n }, () => ({ ...MC, chosen: 'ndaatu', freeRound: true, isRetry: true }))
        const out = insertTips([{ id: 'a' }, ...failed(5)], 0, VOCAB)
        expect(out.filter(e => e.type === 'tip')).toHaveLength(MAX_TIPS)
        // Otra ronda más adelante en la misma lección: ya no hay consejos
        const again = insertTips([...out, ...failed(2)], out.length - 1, VOCAB)
        expect(again.filter(e => e.type === 'tip')).toHaveLength(MAX_TIPS)
    })

    it('un ejercicio que ya tuvo consejo no vuelve a tenerlo', () => {
        const out = insertTips([{ id: 'a' }, { ...MC, chosen: 'ndaatu', freeRound: true, isRetry: true, tipShown: true }], 0, VOCAB)
        expect(out.filter(e => e.type === 'tip')).toHaveLength(0)
    })
})
