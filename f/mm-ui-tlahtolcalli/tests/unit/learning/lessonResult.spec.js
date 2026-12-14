import { describe, it, expect, vi } from 'vitest'
import { resultKind, resultMessage, countUp, RESULT_LINES } from '@/data/learning/lessonResult.js'
import es from '@/i18n/locales/es.json'

describe('mensaje al terminar la lección', () => {
    it('elige el tipo por aciertos, tiempo y EXP', () => {
        expect(resultKind({ performance: 1, seconds: 100, xp: 90 })).toBe('perfectoVeloz')
        expect(resultKind({ performance: 1, seconds: 400, xp: 90 })).toBe('perfecto')
        expect(resultKind({ performance: 0.92, seconds: 400, xp: 95 })).toBe('puntaje')
        expect(resultKind({ performance: 0.85, seconds: 120, xp: 60 })).toBe('veloz')
        expect(resultKind({ performance: 0.8, seconds: 300, xp: 60 })).toBe('bien')
        expect(resultKind({ performance: 0.5, seconds: 700, xp: 20 })).toBe('paciencia')
        expect(resultKind({ performance: 0.65, seconds: 300, xp: 40 })).toBe('vasBien')
        expect(resultKind({ performance: 0.3, seconds: 300, xp: 10 })).toBe('sigue')
    })

    it('todas las frases existen en es.json', () => {
        for (const [kind, n] of Object.entries(RESULT_LINES)) {
            for (let i = 1; i <= n; i++) {
                expect(es.js.lessonResult[`${kind}${i}`]?.titulo, `${kind}${i}`).toBeTruthy()
                expect(es.js.lessonResult[`${kind}${i}`]?.frase, `${kind}${i}`).toBeTruthy()
            }
            expect(es.js.lessonResult[`${kind}${n + 1}`]).toBeUndefined()
        }
    })

    it('devuelve título y frase', () => {
        const m = resultMessage({ performance: 1, seconds: 60, xp: 100 }, () => 0)
        expect(m).toEqual({ kind: 'perfectoVeloz', title: '¡Perfecto!', text: 'Haces que se vea fácil.' })
    })

    it('el conteo termina en el valor final', async () => {
        vi.useFakeTimers()
        const seen = []
        countUp(100, (n) => seen.push(n), { duration: 100, delay: 0 })
        await vi.advanceTimersByTimeAsync(500)
        expect(seen[0]).toBe(0)
        expect(seen.at(-1)).toBe(100)
        vi.useRealTimers()
    })
})
