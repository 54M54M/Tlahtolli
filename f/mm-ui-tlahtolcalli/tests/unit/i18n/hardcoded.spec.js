// Que no se cuelen textos en español fuera de los .json de idioma (src/i18n/locales).
// Revisa las plantillas (.vue): texto entre etiquetas y atributos visibles (placeholder, title, alt, aria-label);
// y los scripts: cadenas con letras del español (á, é, í, ó, ú, ñ, ¿, ¡).
// Excepciones: páginas legales y notas de versión (siguen en español a propósito) y nombres propios.
import { describe, it, expect } from 'vitest'
import fs from 'node:fs'
import path from 'node:path'

const SRC = path.resolve(__dirname, '../../../src')

// Siguen en español a propósito (ver lang.soloEspanol y la nota de las notas de versión)
const SKIP_FILES = [
    'views/public/PrivacyView.vue',
    'views/public/TermsView.vue',
    'data/app/changelog.js',
    'data/app/blog.js',           // entradas del blog: cada texto trae { es, en, pt }
    'i18n/backErrors.js',         // traduce los mensajes del back: el español es la llave
    'entry-prerender.js',
    'router/publicRoutes.js',     // títulos SEO de cada página prerenderizada (cada una en su idioma)
]

// Palabras que no se traducen (marca, nombres propios, unidades)
const ALLOWED = /^(Tlahtolcalli|Toch|Tochin|Ko-fi|Support|Plus|EXP|XP|tomīn|Tianquiz|chimalli|Chimalli|Tonatiuh|Jade|GoatCounter|Sentry|ES|EN|OK|Avatar|·|…|—|-|%|\/|\+|×|✕|✓|›|‹|←|→|↻|∞|♥|☀|🌐|Español|English|tomīn\)?|Blobatar)$/

function walk(dir) {
    return fs.readdirSync(dir, { withFileTypes: true }).flatMap((d) => {
        const p = path.join(dir, d.name)
        if (d.isDirectory()) return d.name === 'locales' || d.name === 'assets' ? [] : walk(p)
        return /\.(vue|js)$/.test(d.name) ? [p] : []
    })
}

const rel = (p) => path.relative(SRC, p).split(path.sep).join('/')
const hasWords = (s) => /[A-Za-zÁÉÍÓÚáéíóúÑñ]{2,}/.test(s)
const SPANISH = /[áéíóúñÁÉÍÓÚÑ¿¡]/

function templateOf(code) {
    code = code.replace(/<!--[\s\S]*?-->/g, '')
    const start = code.indexOf('<template>')
    const end = code.lastIndexOf('</template>')
    return start >= 0 && end > start ? code.slice(start, end) : ''
}

function templateProblems(tpl) {
    const out = []
    const clean = tpl
        .replace(/<!--[\s\S]*?-->/g, '')
        .replace(/<(svg|style|script)\b[\s\S]*?<\/\1>/g, '')
    // Texto entre etiquetas, sin {{ … }} ni valores de atributos (pueden traer «>»)
    const textOnly = clean.replace(/\{\{[\s\S]*?\}\}/g, ' ').replace(/="[^"]*"/g, '=""').replace(/&[a-z]+;/g, ' ')
    for (const m of textOnly.matchAll(/>([^<>]+)</g)) {
        const text = m[1].trim()
        if (!text || !hasWords(text)) continue
        const words = text.split(/\s+/).filter((w) => hasWords(w))
        if (words.every((w) => ALLOWED.test(w.replace(/[.,:;!?()«»"']/g, '')))) continue
        out.push(text.slice(0, 60))
    }
    // Atributos visibles sin «:» (los enlazados pasan por $t)
    for (const m of clean.matchAll(/\s(placeholder|title|alt|aria-label)="([^"]*)"/g)) {
        const text = m[2].trim()
        if (!text || !hasWords(text) || ALLOWED.test(text)) continue
        out.push(`${m[1]}="${text.slice(0, 50)}"`)
    }
    return out
}

function scriptProblems(code) {
    const out = []
    const script = code.includes('<script') ? code.slice(code.indexOf('<script')) : code
    const noComments = script
        .split('\n').filter((l) => !l.includes('i18n-ok')).join('\n')
        .replace(/\/\*[\s\S]*?\*\//g, '')
        .replace(/(^|[^:'"`\\])\/\/.*$/gm, '$1')
    for (const line of noComments.split('\n')) {
        if (/console\.(log|warn|error|info|debug)|^\s*import\b|throw new Error\(['"`]\[/.test(line)) continue
        for (const m of line.matchAll(/(['"`])((?:\\.|(?!\1).)*)\1/g)) {
            const s = m[2]
            if (!SPANISH.test(s)) continue
            if (/^[a-z]+(\.[\w-]+)+$/i.test(s)) continue      // llave de i18n
            if (/^tomīn$|^[ā-ž]+$/i.test(s)) continue
            out.push(s.slice(0, 60))
        }
    }
    return out
}

describe('textos sin traducir', () => {
    const files = walk(SRC).filter((f) => !SKIP_FILES.includes(rel(f)))

    it('no hay texto en español fuera de los .json de idioma', () => {
        const report = []
        for (const f of files) {
            const code = fs.readFileSync(f, 'utf8')
            const found = [
                ...(f.endsWith('.vue') ? templateProblems(templateOf(code)) : []),
                ...scriptProblems(f.endsWith('.vue') ? code.replace(/<template>[\s\S]*<\/template>/, '') : code),
            ]
            if (found.length) report.push(`${rel(f)}:\n  - ${found.join('\n  - ')}`)
        }
        expect(report, `Textos sin traducir (muévelos a src/i18n/locales):\n${report.join('\n')}`).toEqual([])
    })
})
