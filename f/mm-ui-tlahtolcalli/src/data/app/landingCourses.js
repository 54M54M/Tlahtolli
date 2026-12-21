// src/data/app/landingCourses.js
// Cursos de la portada: salen de la base (GET /api/languages/resumen, en caché en el back) para que un curso
// recién publicado aparezca solo. Mientras llegan, o si el back no responde, se ven los de respaldo
// (también son los que quedan en la página prerenderizada).
import { t as tr, lang } from '../../i18n/index.js'

/** Respaldo: los cursos publicados al momento de este build. */
export function fallbackCourses() {
    return [
        { code: 'nhn', name: tr('js.LandingView.nahuatlCentral'), family: 'uto-aztec',
            familyName: tr('js.LanguageGroupSelector.familia.yutoNahua'), description: tr('js.LandingView.varianteNhnEscritaEnOrtografia'),
            variant: null, levels: 6, units: 36, words: 195, exercises: 216 },
        { code: 'hus', name: tr('js.LandingView.tenek'), family: 'maya',
            familyName: tr('js.LanguageGroupSelector.familia.maya'), description: tr('js.LandingView.varianteHusDeSanLuis'),
            variant: tr('js.LandingView.sanLuisPotosi'), levels: 6, units: 36, words: 175, exercises: 216 },
        { code: 'yua', name: tr('js.LandingView.mayaYucateco'), family: 'maya',
            familyName: tr('js.LanguageGroupSelector.familia.maya'), description: tr('js.LandingView.varianteYuaDeLaPeninsula'),
            variant: tr('js.LandingView.peninsulaDeYucatan'), levels: 6, units: 36, words: 213, exercises: 216 },
    ]
}

/** Cursos publicados desde la base; null si no se pudieron traer (se quedan los de respaldo). */
export async function loadLandingCourses() {
    try {
        const { languagesApi } = await import('../../api/apiClient.js')
        const rows = await languagesApi.resumen(lang())
        return Array.isArray(rows) && rows.length ? rows : null
    } catch {
        return null
    }
}

/** Sin mayúsculas, acentos, macrones ni saltillos: «Tének» → «tenek». */
const fold = (s) => String(s ?? '').normalize('NFD').replace(/\p{M}/gu, '').replace(/['’ʼ`´]/g, '').toLowerCase().trim()

/** Busca por nombre, código, variante o familia y agrupa por familia (en el orden en que aparecen). */
export function groupByFamily(courses, query = '') {
    const q = fold(query)
    const groups = new Map()
    for (const c of courses || []) {
        const hay = [c.name, c.code, c.variant, c.familyName, c.nativeName].map(fold).join(' ')
        if (q && !hay.includes(q)) continue
        const key = c.family || 'otros'
        if (!groups.has(key)) groups.set(key, { family: key, name: c.familyName || tr('js.LandingView.otrasFamilias'), items: [] })
        groups.get(key).items.push(c)
    }
    return [...groups.values()]
}
