import { describe, it, expect } from 'vitest'
import { rowName, separatorAfter } from '@/data/social/weeklyTable.js'

describe('tabla de la semana', () => {
    it('separadores: ↑ después de los primeros puestos y ↓ antes de los últimos', () => {
        const marks = (n, top, bottom) => Array.from({ length: n }, (_, i) => separatorAfter(i, n, top, bottom))
        // 13 personas: 5 primeros y 3 últimos
        expect(marks(13, 5, 3)).toEqual([null, null, null, null, 'up', null, null, null, null, 'down', null, null, null])
        // 6 personas: 2 primeros y 1 último
        expect(marks(6, 2, 1)).toEqual([null, 'up', null, null, 'down', null])
        // 2 personas: solo el primero
        expect(marks(2, 1, 0)).toEqual(['up', null])
        // 1 persona: sin separadores
        expect(marks(1, 1, 0)).toEqual([null])
    })

    it('nombre del renglón', () => {
        expect(rowName({ me: true, username: 'samuel' }, 'Tú', 'Usuario')).toBe('Tú')
        expect(rowName({ username: 'ana' }, 'Tú', 'Usuario')).toBe('@ana')
        expect(rowName({ generic: true, username: null }, 'Tú', 'Usuario')).toBe('Usuario')
    })
})
