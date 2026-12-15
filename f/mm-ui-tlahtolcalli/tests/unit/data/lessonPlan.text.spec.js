import { describe, it, expect } from 'vitest'
import {
    tokenize, normalize, translationsOf, splitNote, withNote, tileText, vocabList,
    isQuestion, matchQuestions, checkWordBank, shuffle, mainTranslation,
} from '@/data/learning/lessonPlan.js'
import { seeded } from '../helpers.js'

describe('tokenize / normalize', () => {
    it('quita signos y espacios de sobra', () => {
        expect(tokenize('¿Kēn  tinemi?')).toEqual(['Kēn', 'tinemi'])
        expect(normalize('  ¡Kwalli, NOTLAH!  ')).toBe('kwalli notlah')
    })

    it('conserva macrones, acentos y saltillo', () => {
        expect(normalize("Xquixepe' lii")).toBe("xquixepe' lii")
        expect(normalize('Nāwatl')).toBe('nāwatl')
    })

    it('acepta null o undefined', () => {
        expect(tokenize(null)).toEqual([])
        expect(normalize(undefined)).toBe('')
    })
})

describe('splitNote', () => {
    it.each([
        ['¿cómo estás? (forma común)', '¿cómo estás?', 'forma común'],
        ['gracias (a ustedes)', 'gracias', 'a ustedes'],
        ['mi nombre (formal)', 'mi nombre', 'formal'],
    ])('separa la aclaración de "%s"', (input, text, note) => {
        expect(splitNote(input)).toEqual({ text, note })
    })

    it('deja dentro lo que cambia el significado o va pegado a la palabra', () => {
        expect(splitNote('su nombre (de él o ella)')).toEqual({ text: 'su nombre (de él o ella)', note: '' })
        expect(splitNote('contento(a)')).toEqual({ text: 'contento(a)', note: '' })
    })

    it('quita "(lit. …)" sin volverlo nota', () => {
        expect(splitNote('¿cómo estás? (lit. ¿cómo vives?)')).toEqual({ text: '¿cómo estás?', note: '' })
    })

    it('junta varias aclaraciones', () => {
        expect(splitNote('hola (formal) (a varios)').note).toBe('formal · a varios')
    })
})

describe('withNote', () => {
    it('saca la aclaración de la burbuja a "note"', () => {
        expect(withNote({ answer: '¿Cómo estás? (otra forma)' })).toEqual({ answer: '¿Cómo estás?', note: 'otra forma' })
    })

    it('no toca ejercicios sin aclaración o que ya traen nota', () => {
        const plain = { answer: 'Kwalli' }
        const noted = { answer: 'Hola', note: 'ya' }
        expect(withNote(plain)).toBe(plain)
        expect(withNote(noted)).toBe(noted)
        expect(withNote(null)).toBeNull()
    })
})

describe('tileText / translationsOf', () => {
    it('"su X (de A o B)" se arma como "el X de A/B"', () => {
        expect(tileText('su nombre (de él o ella)')).toBe('el nombre de él/ella')
    })

    it('las aclaraciones no forman parte de la respuesta', () => {
        expect(translationsOf('¿cómo estás? (forma común)')).toEqual(['¿cómo estás?'])
    })

    it('separa alternativas con "/"', () => {
        expect(translationsOf('pase / bienvenido(a)')).toEqual(['pase', 'bienvenido(a)'])
    })

    it('vacío si no hay traducción', () => {
        expect(translationsOf('')).toEqual([])
        expect(translationsOf(null)).toEqual([])
    })
})

describe('vocabList', () => {
    it('acepta objeto o arreglo y quita repetidas y sin traducción', () => {
        const fromObject = vocabList({ Kwalli: { translation: 'bien' }, Sin: { translation: '' } })
        expect(fromObject.map(v => v.word)).toEqual(['Kwalli'])

        const fromArray = vocabList([
            { word: 'Kwalli', translation: 'bien' },
            { word: 'kwalli', translation: 'bueno' },
            { word: 'Notlah', translation: 'gracias' },
        ])
        expect(fromArray.map(v => v.word)).toEqual(['Kwalli', 'Notlah'])
    })

    it('null → []', () => {
        expect(vocabList(null)).toEqual([])
    })
})

describe('isQuestion / matchQuestions', () => {
    it('detecta preguntas por el signo de cierre', () => {
        expect(isQuestion('¿Kēn tinemi?')).toBe(true)
        expect(isQuestion('Kwalli')).toBe(false)
    })

    it('si la burbuja pregunta, todas las opciones llevan signo (en español con ¿…?)', () => {
        expect(matchQuestions(['Kēn tinemi', 'Kwalli?'], '¿Cómo estás?')).toEqual(['Kēn tinemi?', 'Kwalli?'])
        expect(matchQuestions(['cómo estás', 'bien?'], 'Kēn tinemi?', true)).toEqual(['¿cómo estás?', '¿bien?'])
    })

    it('si la burbuja no pregunta, ninguna lleva signo', () => {
        expect(matchQuestions(['Kēn tinemi?', 'Kwalli'], 'Pase')).toEqual(['Kēn tinemi', 'Kwalli'])
    })

    it('sin burbuja: solo se quitan si están mezcladas', () => {
        expect(matchQuestions(['a?', 'b?'], '')).toEqual(['a?', 'b?'])
        expect(matchQuestions(['a?', 'b'], '')).toEqual(['a', 'b'])
    })
})

describe('checkWordBank', () => {
    it('compara sin signos ni mayúsculas', () => {
        expect(checkWordBank(['el', 'nombre', 'de', 'él/ella'], ['el nombre de él/ella'])).toBe(true)
        expect(checkWordBank(['Kēn', 'tinemi'], ['¿kēn tinemi?'])).toBe(true)
        expect(checkWordBank(['tinemi', 'Kēn'], ['Kēn tinemi'])).toBe(false)
        expect(checkWordBank(['x'], undefined)).toBe(false)
    })
})

describe('shuffle', () => {
    it('no modifica la lista original y conserva los elementos', () => {
        const list = [1, 2, 3, 4, 5]
        const out = shuffle(list, seeded(7))
        expect(list).toEqual([1, 2, 3, 4, 5])
        expect([...out].sort()).toEqual(list)
    })
})

describe('parejas de pronombres (él / ella)', () => {
    it.each([
        ['él / ella se llama Juan', ['él se llama Juan', 'ella se llama Juan']],
        ['él / ella está cansado(a)', ['él está cansado', 'ella está cansada']],
        ['¿cómo está él / ella?', ['¿cómo está él?', '¿cómo está ella?']],
        ['ellos / ellas están cansados(as)', ['ellos están cansados', 'ellas están cansadas']],
        ['él / ella', ['él', 'ella']],
        ['su nombre (de él o ella)', ['el nombre de él', 'el nombre de ella']],
        ['pase / bienvenido(a)', ['pase', 'bienvenido(a)']],
        ['lo / la veré', ['lo veré', 'la veré']],
        ['lo / la vi', ['lo vi', 'la vi']],
        ['los / las veo', ['los veo', 'las veo']],
        ['le / les doy agua', ['le doy agua', 'les doy agua']],
        ['me / te llamo', ['me llamo', 'te llamo']],
        ['su / tu casa', ['su casa', 'tu casa']],
        ['nosotros / nosotras estamos cansados(as)', ['nosotros estamos cansados', 'nosotras estamos cansadas']],
        ['este / esta es mi hijo(a)', ['este es mi hijo', 'esta es mi hija']],
        ['es mío / mía', ['es mío', 'es mía']],
        ['con él / ella', ['con él', 'con ella']],
        ['he / she is tired', ['he is tired', 'she is tired']],
        ['hola / buenos días', ['hola', 'buenos días']],
    ])('%s', (text, expected) => {
        expect(translationsOf(text)).toEqual(expected)
    })

    it('la forma que se muestra sale en masculino o femenino', () => {
        expect(mainTranslation('él / ella está cansado(a)', () => 0)).toBe('él está cansado')
        expect(mainTranslation('él / ella está cansado(a)', () => 0.99)).toBe('ella está cansada')
        expect(mainTranslation('pase / bienvenido(a)', () => 0.99)).toBe('pase')
        expect(mainTranslation('lo / la veré', () => 0)).toBe('lo veré')
        expect(mainTranslation('lo / la veré', () => 0.99)).toBe('la veré')
    })
})
