// Sonido de cada letra del alfabeto en el glosario: «x» → «sh», «xa» → «sha» (components/language/LetterSheet.vue).
// En la base, pronunciation es el sonido escrito como se lee en español y hint una pista opcional.

const norm = (s) => String(s ?? '').toLowerCase().replace(/[’']/g, "'").trim()

// Vocales largas: su sonido se muestra aunque se escriba igual (aa → «aa»), así se ven igual en todos los idiomas
const LONG = ['longVowel', 'brokenVowel']

/** Sonido para mostrar debajo de la letra; vacío si es igual a la letra (b → b no se repite), salvo vocales largas. */
export function letterSound(c) {
    const p = c?.pronunciation
    if (!p) return ''
    if (norm(p) === norm(c.letter) && !LONG.includes(c.type)) return ''
    return p
}

/** ¿El sonido sirve para leer sílabas? (corto y sin espacios: sh, dy, w, k…) */
function isSpelling(c) {
    const p = c?.pronunciation
    return !!p && !/\s/.test(p) && p.length <= 3 && norm(p) !== norm(c.letter)
}

/**
 * Sílabas de la letra con su sonido: [{ written: 'xa', sound: 'sha' }].
 * Consonantes y dígrafos con sílabas. La sílaba puede traer su sonido entre paréntesis («ka (ka)»);
 * si no, se arma con el sonido de la letra. Si el sonido es igual a lo escrito, sound va vacío.
 */
export function syllableSounds(c) {
    if (!c?.syllables || !['consonant', 'digraph'].includes(c.type)) return []
    const L = norm(c.letter)
    const out = []
    for (const raw of Object.values(c.syllables)) {
        if (!raw) continue
        const text = String(raw)
        const written = text.split(' ')[0]
        const given = text.match(/\(([^)]+)\)/)?.[1] ?? ''
        let sound = ''
        if (given && norm(given) !== norm(written)) sound = given
        else if (!given && isSpelling(c) && norm(written).startsWith(L)) sound = c.pronunciation + written.slice(c.letter.length)
        out.push({ written, sound })
    }
    return out
}
