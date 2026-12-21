// Idioma de la interfaz (vue-i18n). Textos en src/i18n/locales/{es,en,pt}.json (pt = portugués de Brasil).
//  · Se guarda en este dispositivo (localStorage) y en la cuenta (ta_users.ui_lang), para usarlo en otros dispositivos.
//  · Al cambiarlo se recarga la app: así también se traducen los textos que se arman al cargar los módulos.
//  · Las lecciones siguen saliendo del curso (en español mientras un curso no tenga traducción).
import { createI18n } from 'vue-i18n'
import es from './locales/es.json'
import en from './locales/en.json'
import pt from './locales/pt.json'

export const LANGS = ['es', 'en', 'pt']
const KEY = 'tl-ui-lang'
const EXPLICIT = 'tl-ui-lang-set'

/** /en o /pt (portada en inglés o portugués): la app abre en ese idioma si la persona no eligió otro en este dispositivo. */
function fromPath() {
    try {
        const p = typeof window !== 'undefined' ? window.location.pathname : ''
        return LANGS.find((l) => l !== 'es' && (p === `/${l}` || p.startsWith(`/${l}/`))) || null
    } catch { return null }
}

function explicitHere() {
    try { return localStorage.getItem(EXPLICIT) === '1' } catch { return false }
}

function initial() {
    const byPath = !explicitHere() && fromPath()
    if (byPath) {
        try { localStorage.setItem(KEY, byPath) } catch { /* modo privado */ }
        return byPath
    }
    return stored() || 'es'
}

function stored() {
    try {
        const s = localStorage.getItem(KEY)
        return LANGS.includes(s) ? s : null
    } catch { return null }
}

export const i18n = createI18n({
    legacy: false,
    globalInjection: true,
    locale: initial(),
    fallbackLocale: 'es',
    messages: { es, en, pt },
    missingWarn: false,
    fallbackWarn: false,
})

if (typeof document !== 'undefined') document.documentElement.lang = i18n.global.locale.value

/** t() para usar fuera de los componentes (data/, stores/, router). */
export const t = (...args) => i18n.global.t(...args)

/** Formato de fechas y números según el idioma: es-MX | en-US | pt-BR. */
const DATE_LOCALES = { es: 'es-MX', en: 'en-US', pt: 'pt-BR' }
export const dateLocale = () => DATE_LOCALES[i18n.global.locale.value] || 'es-MX'

/** Portada de cada idioma: / (español), /en, /pt. */
export const landingPath = (l) => (l === 'es' ? '/' : `/${l}`)

/** Idioma actual: 'es' | 'en' | 'pt'. */
export const lang = () => i18n.global.locale.value

/** ¿La persona eligió el idioma en este dispositivo? (si no, manda el de su cuenta al iniciar sesión) */
export function langChosenHere() {
    try { return localStorage.getItem(EXPLICIT) === '1' } catch { return false }
}

/**
 * Cambia el idioma. Con reload (por defecto) recarga la app para que todo salga en el nuevo idioma.
 * explicit: lo eligió la persona (selector) y no viene de su cuenta.
 */
export function setLang(l, { reload = true, explicit = true } = {}) {
    if (!LANGS.includes(l)) return
    const changed = l !== lang()
    try {
        localStorage.setItem(KEY, l)
        if (explicit) localStorage.setItem(EXPLICIT, '1')
    } catch { /* modo privado: solo esta sesión */ }
    i18n.global.locale.value = l
    if (typeof document !== 'undefined') document.documentElement.lang = l
    if (changed && reload && typeof window !== 'undefined') window.location.reload()
}

/** Nombre del idioma en el idioma actual de la app: es → «Español» / «Spanish». */
export const langName = (l) => t(`lang.${l}`)
