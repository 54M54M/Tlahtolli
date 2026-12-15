// Arma la secuencia de una lección (estilo Duolingo) con lo que ya hay en la base:
// los ejercicios escritos de la unidad + el vocabulario de la unidad + el de las unidades anteriores.
//
//   1. Palabra nueva   → la frase en la lengua; el usuario arma la traducción con fichas
//   2. Reconocer       → "Selecciona la traducción correcta" (español → lengua), unos ejercicios después
//   3. Ejercicios de la unidad (los de la base), intercalados con
//   4. Repaso          → palabras de unidades anteriores (español ↔ lengua)
//   5. Armar la frase  → frases de varias palabras: se arman en la lengua con fichas
//   6. Error anterior  → lo que se falló se repite al final (una vez)
//
// No necesita contenido nuevo: si la unidad no tiene vocabulario, la lección queda como antes
// (solo los ejercicios de la base). Los ejercicios generados no dan XP propia: la XP de la lección sigue
// siendo la de los ejercicios de la base (ver LessonView.calculateEarnedPoints).
import { t as tr } from '../../i18n/index.js'

export const BADGE = {
    NEW: 'new',          // Palabra nueva
    REVIEW: 'review',    // Repaso
    MISTAKE: 'mistake',  // Error anterior
}

const LIMITS = {
    intros: 4,      // palabras nuevas presentadas con fichas
    recognize: 3,   // "selecciona la traducción" de palabras nuevas
    reviews: 2,     // palabras de unidades anteriores
    builds: 2,      // frases de varias palabras para armar en la lengua
    distractors: 3, // fichas de más en cada banco
    pairs: 5,       // parejas en "Selecciona los pares" (mínimo 4)
}

const CHARACTERS = ['citlali', 'coltzin', 'neza', 'tonatiuh']
const PUNCT = /[¿?¡!.,;:"“”«»]/g

// ── utilidades ────────────────────────────────────────────────────────────────

export function shuffle(list, rnd = Math.random) {
    const a = [...list]
    for (let i = a.length - 1; i > 0; i--) {
        const j = Math.floor(rnd() * (i + 1));
        [a[i], a[j]] = [a[j], a[i]]
    }
    return a
}

/** Palabras de una frase, sin signos (para fichas y para comparar). */
export function tokenize(text) {
    return String(text ?? '')
        .replace(PUNCT, ' ')
        .split(/\s+/)
        .map(t => t.trim())
        .filter(Boolean)
}

/** Para comparar respuestas: minúsculas, sin signos, espacios simples. Conserva macrones y acentos. */
export function normalize(text) {
    return tokenize(text).join(' ').toLocaleLowerCase('es')
}

// Pronombres que se escriben en pareja ("él / ella", "lo / la veré", "su / tu casa"): no son dos traducciones
// distintas sino la misma frase en dos formas, así que se vuelven dos versiones completas de la frase.
// Lista completa en español (personales, de objeto, reflexivos, posesivos y demostrativos) y en inglés, para
// cualquier lección o idioma. Las formas largas van antes que las cortas (nosotros antes que nos, las antes que la).
const PRONOUN_LIST = [
    // personales de sujeto y con preposición
    'nosotros', 'nosotras', 'vosotros', 'vosotras', 'ustedes', 'usted', 'ellos', 'ellas', 'ella', 'él', 'tú', 'yo', // i18n-ok
    'conmigo', 'contigo', 'consigo', 'mí', 'ti', 'sí', // i18n-ok
    // de objeto y reflexivos
    'los', 'las', 'les', 'lo', 'la', 'le', 'nos', 'os', 'me', 'te', 'se', // i18n-ok
    // posesivos
    'nuestros', 'nuestras', 'nuestro', 'nuestra', 'vuestros', 'vuestras', 'vuestro', 'vuestra', // i18n-ok
    'míos', 'mías', 'mío', 'mía', 'tuyos', 'tuyas', 'tuyo', 'tuya', 'suyos', 'suyas', 'suyo', 'suya', // i18n-ok
    'mis', 'tus', 'sus', 'mi', 'tu', 'su', // i18n-ok
    // demostrativos
    'aquellos', 'aquellas', 'aquello', 'aquella', 'aquel', 'estos', 'estas', 'esto', 'esta', 'este', // i18n-ok
    'esos', 'esas', 'eso', 'esa', 'ese', // i18n-ok
    // inglés
    'themselves', 'himself', 'herself', 'itself', 'myself', 'yourself', 'ourselves', 'yourselves', // i18n-ok
    'theirs', 'their', 'them', 'they', 'hers', 'her', 'his', 'him', 'she', 'he', 'it', 'its', // i18n-ok
    'ours', 'our', 'us', 'we', 'yours', 'your', 'you', 'mine', 'my', 'me', 'i', // i18n-ok
    'these', 'those', 'this', 'that', // i18n-ok
]
const PRONOUN = `(?:${[...new Set(PRONOUN_LIST)].join('|')})` // i18n-ok
const PRONOUN_PAIR = new RegExp(`(^|[\\s¿¡(])(${PRONOUN})\\s*/\\s*(${PRONOUN})(?=$|[\\s?!.,)])`, 'giu') // i18n-ok
const PAIR_IN_TEXT = new RegExp(`(^|[\\s¿¡])(${PRONOUN})/(${PRONOUN})(?=$|[\\s?!.,])`, 'iu') // i18n-ok
// Concordancia de "cansado(a)": con la forma femenina va en femenino; con la masculina, en masculino
const FEMININE = /^(ella|ellas|nosotras|vosotras|la|las|nuestra|nuestras|vuestra|vuestras|mía|mías|tuya|tuyas|suya|suyas|aquella|aquellas|esta|estas|esa|esas|she|her|hers|herself)$/i // i18n-ok
const MASCULINE = /^(él|ellos|nosotros|vosotros|lo|los|nuestro|nuestros|vuestro|vuestros|mío|míos|tuyo|tuyos|suyo|suyos|aquel|aquellos|este|estos|ese|esos|he|him|his|himself)$/i // i18n-ok

/** "él / ella se llama Juan" → "él/ella se llama Juan" (si no, el "/" la partía en "él" y "ella se llama Juan"). */
export function joinPronouns(text) {
    return String(text ?? '').replace(PRONOUN_PAIR, (_, pre, a, b) => `${pre}${a}/${b}`)
}

/** Concordancia con el pronombre: "cansado(a)" → "cansada" con ella, "cansado" con él; "cansados(as)" igual. */
function agree(text, pronoun) {
    if (FEMININE.test(pronoun)) {
        return text
            .replace(/(\p{L}+)os\(as\)/gu, '$1as')
            .replace(/(\p{L}+)o\(a\)/gu, '$1a')
            .replace(/(\p{L}+)\(a\)/gu, '$1a')
    }
    if (MASCULINE.test(pronoun)) return text.replace(/(\p{L}+)\((?:a|as)\)/gu, '$1')
    return text
}

/**
 * Versiones de una frase con pareja de pronombres, cada una con su concordancia:
 *   "él/ella está cansado(a)" → ["él está cansado", "ella está cansada"]
 *   "el nombre de él/ella"    → ["el nombre de él", "el nombre de ella"]
 *   "pase"                    → ["pase"]
 */
export function genderVariants(text) {
    const t = String(text ?? '')
    const m = t.match(PAIR_IN_TEXT)
    if (!m) return [t]
    const at = m.index + m[1].length
    const whole = m[2].length + 1 + m[3].length
    return [m[2], m[3]].map(p => agree(t.slice(0, at) + p + t.slice(at + whole), p))
}

const splitAlternatives = (translation) =>
    joinPronouns(String(translation ?? '').replace(/\(lit\.[^)]*\)/gi, ''))
        .split(/\s+\/\s*|\s*\/\s+/)
        .map(s => tileText(s))
        .filter(Boolean)

/**
 * Traducciones aceptadas de una entrada de vocabulario (ya listas para fichas, ver tileText).
 * Solo separa en el "/" con espacios; "él / ella" da la frase en masculino y en femenino:
 *   "¿cómo estás? (lit. ¿cómo vives?)" → ["¿cómo estás?"]
 *   "pase / bienvenido(a)"             → ["pase", "bienvenido(a)"]
 *   "su nombre (de él o ella)"         → ["el nombre de él", "el nombre de ella"]
 *   "él / ella está cansado(a)"        → ["él está cansado", "ella está cansada"]
 */
export function translationsOf(translation) {
    return splitAlternatives(translation).flatMap(genderVariants)
}

/**
 * La traducción que se muestra o se arma en un ejercicio: la primera forma; si es "él / ella", una de las dos
 * al azar (así salen las dos a lo largo del curso). Las demás siguen siendo respuestas aceptadas.
 */
export function mainTranslation(translation, rnd = Math.random) {
    const first = splitAlternatives(translation)[0]
    if (first === undefined) return ''
    const options = genderVariants(first)
    return options[Math.floor(rnd() * options.length)] ?? options[0]
}

/**
 * Separa las aclaraciones entre paréntesis del texto de una traducción. Se muestran en letra chica debajo
 * de la burbuja y nunca cuentan como parte de la respuesta:
 *   "¿cómo estás? (forma común)" → { text: "¿cómo estás?", note: "forma común" }
 *   "gracias (a ustedes)"         → { text: "gracias", note: "a ustedes" }
 * Se quedan en el texto (sí cambian el significado o son parte de la palabra):
 *   "su nombre (de él o ella)"    → igual (tileText lo vuelve "el nombre de él/ella")
 *   "contento(a)"                 → igual (pegado a la palabra)
 * "(lit. ...)" se quita.
 */
export function splitNote(text) {
    const notes = []
    const out = String(text ?? '')
        .replace(/\s*\(lit\.[^)]*\)/gi, '')
        .replace(/\s\(([^)]*)\)/g, (whole, inner) => {
            if (/^de\s/i.test(inner.trim())) return whole
            if (inner.trim()) notes.push(inner.trim())
            return ''
        })
        .replace(/\s+/g, ' ')
        .trim()
    return { text: out, note: notes.join(' · ') }
}

/** Ejercicio con la aclaración de su burbuja aparte (answer sin paréntesis + note). */
export function withNote(ex) {
    if (!ex || ex.note || typeof ex.answer !== 'string') return ex
    const { text, note } = splitNote(ex.answer)
    return note ? { ...ex, answer: text, note } : ex
}

/**
 * Traducción lista para armarse con fichas (sin paréntesis que dejen fichas como "(de" o "ella)"):
 *   "su nombre (de él o ella)" → "el nombre de él/ella"
 *   "mi nombre (formal)"       → "mi nombre"   (la aclaración no es parte de la respuesta: splitNote)
 *   "contento(a)"              → "contento(a)"   (pegado a la palabra: se queda igual, es una sola ficha)
 */
export function tileText(text) {
    let su = false
    const out = splitNote(text).text
        .replace(/\s\(([^)]*)\)/g, (_, inner) => {
            const body = inner.trim().replace(/\s+o\s+/g, '/').replace(/\s*\/\s*/g, '/')
            if (/^de\s/i.test(body)) su = true
            return ' ' + body
        })
        .replace(/\s+/g, ' ')
        .trim()
    // "su nombre de él/ella" → "el nombre de él/ella": el "de ..." ya dice de quién es
    return su ? out.replace(/^su\s/i, 'el ') : out
}

/** Vocabulario como lista [{ word, translation, pronunciation }], venga como objeto o arreglo. */
export function vocabList(vocab) {
    if (!vocab) return []
    const list = Array.isArray(vocab)
        ? vocab
        : Object.entries(vocab).map(([word, v]) => ({ word, ...(v || {}) }))
    const seen = new Set()
    return list.filter(v => {
        const key = normalize(v?.word)
        if (!key || !translationsOf(v.translation).length || seen.has(key)) return false
        seen.add(key)
        return true
    })
}

function pickCharacter(authored, rnd) {
    const fromUnit = authored.map(e => e.character).filter(Boolean)
    const pool = fromUnit.length ? fromUnit : CHARACTERS
    return pool[Math.floor(rnd() * pool.length)]
}

/** Fichas de distracción: palabras de otras frases que no estén en la respuesta. */
function distractorTiles(answerTokens, sourcePhrases, count, rnd) {
    const used = new Set(answerTokens.map(t => t.toLocaleLowerCase('es')))
    const pool = []
    for (const phrase of shuffle(sourcePhrases, rnd)) {
        for (const tok of tokenize(phrase)) {
            const key = tok.toLocaleLowerCase('es')
            if (!used.has(key)) { used.add(key); pool.push(tok) }
        }
    }
    return shuffle(pool, rnd).slice(0, count)
}


// ── opciones de opción múltiple ───────────────────────────────────────────────

/** Siempre 4 opciones. */
export const OPTIONS = 4

export const isQuestion = (text) => /\?\s*$/.test(String(text ?? '').trim())
const stripQuestion = (text) => String(text ?? '').replace(/[¿?]/g, '').replace(/\s+/g, ' ').trim()

/** Significados de una traducción sin aclaraciones entre paréntesis: "bien (forma común) / bueno" → ["bien", "bueno"]. */
function meaningKeys(translation) {
    return joinPronouns(String(translation ?? '').replace(/\([^)]*\)/g, ''))
        .split(/\s+\/\s*|\s*\/\s+/)
        .map(s => normalize(s))
        .filter(Boolean)
}

/**
 * Distractores sin repetir: primero del mismo tipo que la correcta (pregunta con pregunta, frase con frase),
 * así el signo "?" no delata la respuesta; si no alcanzan, se completan con las del otro tipo.
 */
export function pickDistractors(correct, candidates, count, rnd = Math.random) {
    const seen = new Set([normalize(correct)])
    const unique = []
    for (const c of shuffle(candidates, rnd)) {
        const key = normalize(c)
        if (key && !seen.has(key)) { seen.add(key); unique.push(c) }
    }
    const q = isQuestion(correct)
    const same = unique.filter(c => isQuestion(c) === q)
    const other = unique.filter(c => isQuestion(c) !== q)
    return [...same, ...other].slice(0, count)
}

/**
 * Los signos de las opciones siguen al texto de la burbuja:
 *   "¿Cómo estás?"     → todas con signo: [Kēn tinemi?] [Kēn motōka?] [Timoittaske?] [Ximopanōlti?]
 *   "pase / bienvenido" → todas sin signo
 * En español se ponen los dos signos (¿…?); en la lengua solo el de cierre, como se escribe en el curso.
 * Sin texto en la burbuja: si se mezclan, se quitan a todas.
 */
export function matchQuestions(options, prompt, spanishOptions = false) {
    if (!String(prompt ?? '').trim()) {
        const qs = options.filter(isQuestion).length
        return qs === 0 || qs === options.length ? options : options.map(stripQuestion)
    }
    if (!isQuestion(prompt)) return options.map(stripQuestion)
    return options.map(o => {
        const base = stripQuestion(o)
        return spanishOptions ? `¿${base}?` : `${base}?` // i18n-ok
    })
}

/**
 * Ejercicio de opción múltiple de la base: lo completa a 4 opciones con vocabulario del mismo idioma que sus
 * opciones (lengua o español) y pone los signos de pregunta según la burbuja (matchQuestions). La correcta se conserva.
 */
export function completeChoices(ex, vocab, rnd = Math.random) {
    ex = withNote(ex)
    if (ex?.type === 'word-bank') return cleanTiles(ex)
    if (ex?.type !== 'multiple-choice' || !Array.isArray(ex.options)) return ex
    const correct = ex.options[ex.correctAnswer]
    if (correct === undefined) return ex
    let options = [...ex.options]
    const words = vocab.map(v => v.word)
    const natives = vocab.map(v => translationsOf(v.translation)[0])
    const has = list => options.filter(o => list.some(w => normalize(w) === normalize(o))).length
    const spanish = has(natives) > has(words) // ¿las opciones están en español o en la lengua?
    if (options.length < OPTIONS) {
        const source = spanish ? natives : words
        const extra = pickDistractors(correct, [...options.filter(o => o !== correct), ...source], OPTIONS - 1, rnd)
            .filter(o => !options.some(x => normalize(x) === normalize(o)))
        options = shuffle([...options, ...extra].slice(0, OPTIONS), rnd)
    }
    options = matchQuestions(options, ex.answer, spanish)
    const key = normalize(correct)
    return { ...ex, options, correctAnswer: options.findIndex(o => normalize(o) === key) }
}

/** Fichas de un ejercicio de la base: fuera las de distracción con paréntesis sueltos ("(de", "ella)"). */
function cleanTiles(ex) {
    if (!Array.isArray(ex.tiles)) return ex
    const answer = new Set((ex.accepted || []).flatMap(a => tokenize(a)).map(t => t.toLocaleLowerCase('es')))
    const tiles = ex.tiles.filter(t => answer.has(String(t).toLocaleLowerCase('es')) || !/[()]/.test(t))
    return tiles.length === ex.tiles.length ? ex : { ...ex, tiles }
}

// ── generadores de ejercicios ─────────────────────────────────────────────────

/** Palabra nueva: la frase en la lengua; se arma la traducción al español con fichas. */
function introExercise(v, all, ctx) {
    const main = mainTranslation(v.translation, ctx.rnd)
    const alts = translationsOf(v.translation).filter(t => t !== main)
    const answer = tokenize(main).map(t => t.toLocaleLowerCase('es'))
    const others = all.filter(o => o !== v).flatMap(o => translationsOf(o.translation))
    return {
        type: 'word-bank',
        generated: true,
        badge: BADGE.NEW,
        question: tr('lesson.traduceEstaFrase'),
        answer: v.word,                       // se muestra en la burbuja (con pista al tocarla)
        tiles: shuffle([...answer, ...distractorTiles(answer, others, LIMITS.distractors, ctx.rnd)
            .map(t => t.toLocaleLowerCase('es'))], ctx.rnd),
        accepted: [main, ...alts],
        explanation: `${v.word}: ${v.translation}`,
        character: pickCharacter(ctx.authored, ctx.rnd),
        vocabWord: v.word,
    }
}

/** Opción múltiple generada. direction 'to-target': español → lengua; 'to-native': lengua → español. */
function choiceExercise(v, all, ctx, direction, badge) {
    const toTarget = direction === 'to-target'
    const label = x => toTarget ? x.word : mainTranslation(x.translation, ctx.rnd)
    const correct = label(v)
    // Fuera los sinónimos: "bien" (xneza) y "bien (forma común)" (galán) no pueden ser correcta y distractor a la vez
    const mine = new Set(meaningKeys(v.translation))
    const candidates = [...all, ...ctx.extra]
        .filter(x => x.word !== v.word && !meaningKeys(x.translation).some(k => mine.has(k)))
        .map(label)
    const others = pickDistractors(correct, candidates, OPTIONS - 1, ctx.rnd)
    if (others.length < OPTIONS - 1) return null // sin 4 opciones distintas no se muestra
    const prompt = toTarget ? mainTranslation(v.translation, ctx.rnd) : v.word
    const options = matchQuestions(shuffle([correct, ...others], ctx.rnd), prompt, !toTarget)
    return {
        type: 'multiple-choice',
        generated: true,
        badge,
        question: toTarget ? tr('lesson.seleccionaLaTraduccion') : tr('lesson.queSignifica'),
        answer: prompt,
        note: toTarget ? splitNote(v.translation).note : '',
        options,
        correctAnswer: options.findIndex(o => normalize(o) === normalize(correct)),
        explanation: `${v.word}: ${v.translation}`,
        character: pickCharacter(ctx.authored, ctx.rnd),
        vocabWord: v.word,
    }
}

/** Armar la frase en la lengua: el español en la burbuja, fichas con las palabras en la lengua. */
function buildExercise(v, all, ctx) {
    const answer = tokenize(v.word)
    const others = all.filter(o => o !== v).map(o => o.word)
    return {
        type: 'word-bank',
        generated: true,
        badge: null,
        question: tr('lesson.armaLaFrase'),
        answer: mainTranslation(v.translation, ctx.rnd),
        note: splitNote(v.translation).note,       // p. ej. "forma común": dice cuál de las formas se pide
        tiles: shuffle([...answer, ...distractorTiles(answer, others, LIMITS.distractors, ctx.rnd)], ctx.rnd),
        accepted: [v.word],
        explanation: `${v.word}: ${v.translation}`,
        character: pickCharacter(ctx.authored, ctx.rnd),
        vocabWord: v.word,
        targetLanguage: true,
    }
}

// ── plan ──────────────────────────────────────────────────────────────────────

/**
 * @param {object}   p
 * @param {object[]} p.exercises    ejercicios de la unidad (de la base)
 * @param {object}   p.vocabulary   vocabulario de la unidad (objeto { palabra: {...} } o arreglo)
 * @param {object[]} [p.review]     vocabulario de unidades anteriores (para repasar)
 * @param {object[]} [p.extra]      vocabulario de otras unidades (solo para completar opciones a 4)
 * @param {string}   [p.languageName]
 * @param {function} [p.rnd]        aleatorio (para pruebas)
 * @returns {object[]} ejercicios en orden
 */
export function buildLessonPlan({ exercises = [], vocabulary, review = [], extra = [], languageName = 'la lengua', rnd = Math.random }) {
    const reviewList = vocabList(review)
    const allVocab = vocabList([...vocabList(vocabulary), ...reviewList, ...vocabList(extra)])
    // Los de la base también salen con 4 opciones y signos uniformes
    const authored = exercises.map(e => ({ ...completeChoices(e, allVocab, rnd), generated: false }))
    const reviewKeys = new Set(reviewList.map(v => normalize(v.word)))
    // Nuevas = las de la unidad que no se vieron en unidades anteriores
    const unitList = vocabList(vocabulary)
    const fresh = unitList.filter(v => !reviewKeys.has(normalize(v.word)))
    if (!unitList.length) return authored

    const ctx = { authored, rnd, languageName, extra: vocabList(extra) }
    const pool = [...unitList, ...reviewList] // para opciones y fichas de distracción

    // Primero las de una sola idea (más cortas), luego las frases
    const byLength = [...fresh].sort((a, b) => tokenize(a.word).length - tokenize(b.word).length)
    const intros = byLength.slice(0, LIMITS.intros)

    const plan = []
    // 1–2. Presentar cada palabra y reconocer la anterior un par de pasos después (repetición espaciada)
    intros.forEach((v, i) => {
        plan.push(introExercise(v, pool, ctx))
        if (i > 0 && i - 1 < LIMITS.recognize) {
            const ex = choiceExercise(intros[i - 1], pool, ctx, 'to-target', null)
            if (ex) plan.push(ex)
        }
    })
    if (intros.length && intros.length - 1 < LIMITS.recognize) {
        const ex = choiceExercise(intros[intros.length - 1], pool, ctx, 'to-target', null)
        if (ex) plan.push(ex)
    }

    // 3–4. Ejercicios de la unidad intercalados con repaso de unidades anteriores
    const reviews = shuffle(reviewList, rnd).slice(0, LIMITS.reviews)
        .map((v, i) => choiceExercise(v, pool, ctx, i % 2 ? 'to-target' : 'to-native', BADGE.REVIEW))
        .filter(Boolean)
    const middle = shuffle(authored, rnd)
    reviews.forEach((ex, i) => {
        const at = Math.min(middle.length, Math.floor(((i + 1) * middle.length) / (reviews.length + 1)) + i)
        middle.splice(at, 0, ex)
    })
    plan.push(...middle)

    // 5. Selecciona los pares con lo ya visto (presentadas + repaso; si no alcanza, el resto de la unidad)
    const seen = intros.length + reviewList.length >= 4 ? [...intros, ...reviewList] : [...unitList, ...reviewList]
    const pairs = matchExercise(vocabList(seen), rnd)
    if (pairs) plan.push(pairs)

    // 6. Armar frases de varias palabras (las de la unidad primero)
    const phrases = [...unitList].filter(v => tokenize(v.word).length > 1)
    shuffle(phrases, rnd).slice(0, LIMITS.builds).forEach(v => plan.push(buildExercise(v, pool, ctx)))

    return plan.map((ex, i) => ({ ...ex, planIndex: i }))
}

/**
 * "Selecciona los pares": náhuatl a la izquierda, español a la derecha, las dos columnas revueltas.
 * Solo palabras ya vistas y sin parejas que se confundan (misma traducción, o una contenida en otra:
 * "Kwalli" / "Kwalli ninemi"). Sin 4 parejas posibles no sale.
 */
export function matchExercise(seen, rnd = Math.random) {
    const has = (a, b) => (' ' + a + ' ').includes(' ' + b + ' ') || (' ' + b + ' ').includes(' ' + a + ' ')
    const picked = []
    for (const v of shuffle(seen, rnd)) {
        const meanings = translationsOf(v.translation)
        if (!meanings.length) continue
        const w = normalize(v.word)
        const ms = meanings.map(normalize)
        const clash = picked.some(p => has(p.w, w) || p.ms.some(a => ms.some(b => has(a, b))))
        if (clash || !w) continue
        picked.push({ word: v.word, meaning: meanings[0], w, ms })
        if (picked.length === LIMITS.pairs) break
    }
    if (picked.length < 4) return null
    const idx = picked.map((_, i) => i)
    return {
        type: 'match',
        generated: true,
        question: tr('lesson.seleccionaLosPares'),
        pairs: picked.map(({ word, meaning }) => ({ word, meaning })),
        left: shuffle(idx, rnd),
        right: shuffle(idx, rnd),
    }
}

/**
 * Repaso rápido (Tianquiz → regala energía): solo palabras ya vistas, sin palabras nuevas.
 * `count` de opción múltiple (alternando lengua → español y español → lengua) y "Selecciona los pares" si alcanza.
 * @param {object[]|object} p.seen vocabulario de las lecciones terminadas
 */
export function buildQuickReview({ seen = [], count = 4, rnd = Math.random } = {}) {
    const pool = vocabList(seen)
    const ctx = { authored: [], rnd, languageName: '', extra: [] }
    const out = []
    for (const v of shuffle(pool, rnd)) {
        if (out.length >= count) break
        const ex = choiceExercise(v, pool, ctx, out.length % 2 ? 'to-target' : 'to-native', BADGE.REVIEW)
        if (ex) out.push(ex)
    }
    const pairs = matchExercise(pool, rnd)
    if (pairs) out.push(pairs)
    return out.map((ex, i) => ({ ...ex, planIndex: i }))
}

/**
 * Repaso de errores (Tianquiz): un ejercicio por cada palabra que más se falla (focus), en las dos direcciones,
 * con opciones de todo lo visto (seen). Al final, pares con esas mismas palabras si alcanzan.
 */
export function buildMistakesReview({ focus = [], seen = [], count = 6, rnd = Math.random } = {}) {
    const words = vocabList(focus)
    const pool = vocabList([...words, ...vocabList(seen)])
    const ctx = { authored: [], rnd, languageName: '', extra: [] }
    const out = []
    for (const v of words) {
        if (out.length >= count) break
        const ex = choiceExercise(v, pool, ctx, out.length % 2 ? 'to-native' : 'to-target', BADGE.MISTAKE)
        if (ex) out.push(ex)
    }
    const pairs = words.length >= 3 ? matchExercise(words, rnd) : null
    if (pairs) out.push(pairs)
    return out.map((ex, i) => ({ ...ex, planIndex: i }))
}

/** Copia de un ejercicio fallado para repetirlo al final ("Error anterior"). */
export function mistakeRetry(ex, rnd = Math.random) {
    const copy = { ...ex, badge: BADGE.MISTAKE, isRetry: true }
    if (ex.type === 'word-bank' && Array.isArray(ex.tiles)) copy.tiles = shuffle(ex.tiles, rnd)
    if (ex.type === 'match' && Array.isArray(ex.pairs)) {
        copy.left = shuffle(ex.left, rnd)
        copy.right = shuffle(ex.right, rnd)
    }
    if (ex.type === 'multiple-choice' && Array.isArray(ex.options)) {
        const correct = ex.options[ex.correctAnswer]
        copy.options = shuffle(ex.options, rnd)
        copy.correctAnswer = copy.options.indexOf(correct)
    }
    return copy
}

/** ¿Las fichas elegidas forman una respuesta aceptada? */
export function checkWordBank(selectedTiles, accepted) {
    const got = normalize(selectedTiles.join(' '))
    return (accepted || []).some(a => normalize(a) === got)
}
