// src/data/learning/streak.js
import { ref } from 'vue'
import { t as tr } from '../../i18n/index.js'
// Nivel de la racha según los días seguidos: cambia el color del fuego (StreakFlame.vue) y del número.
//   0 → gris · 1–49 → fuego normal · 50–199 → rojo · 200–499 → morado · 500+ → azul

export const STREAK_TIERS = [
    { min: 500, id: 'azul',    name: tr('js.streak.fuegoAzul'),    outer: '#2563EB', inner: '#67E8F9', text: 'text-sky-300',    glow: true },
    { min: 200, id: 'morado',  name: tr('js.streak.fuegoMorado'),  outer: '#7C3AED', inner: '#E879F9', text: 'text-violet-300' , glow: true },
    { min: 50,  id: 'rojo',    name: tr('js.streak.fuegoRojo'),    outer: '#DC2626', inner: '#FB923C', text: 'text-red-400',     glow: false },
    { min: 1,   id: 'normal',  name: tr('js.streak.fuego'),         outer: '#F97316', inner: '#FCD34D', text: 'text-amber-300',   glow: false },
    { min: 0,   id: 'apagado', name: tr('js.streak.sinRacha'),     outer: '#6B7280', inner: '#9CA3AF', text: 'text-gray-400',    glow: false },
]

export function streakTier(days) {
    const n = Number(days) || 0
    return STREAK_TIERS.find(t => n >= t.min) ?? STREAK_TIERS[STREAK_TIERS.length - 1]
}

// ─────────────────────────────────────────────
// Semana de la racha (Estadísticas y final de lección)
// ─────────────────────────────────────────────
export const WEEK_LABELS = tr('js.streak.semanaLetras').split(',')
export const WEEK_NAMES = tr('js.streak.semanaNombres').split(',')

/** Metas de racha: el "reto" es la siguiente que falta. */
export const STREAK_GOALS = [3, 7, 14, 30, 50, 100, 200, 365, 500, 1000]

const pad = (n) => String(n).padStart(2, '0')
export const isoDay = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
export const parseDay = (iso) => {
    const [y, m, d] = String(iso).slice(0, 10).split('-').map(Number)
    return new Date(y, m - 1, d)
}
export const addDays = (d, n) => new Date(d.getFullYear(), d.getMonth(), d.getDate() + n)

/** Estado de la racha a partir del usuario del back (streak ya viene en 0 si se rompió). */
export function streakSnapshot(user) {
    return {
        streak: Number(user?.streak) || 0,
        today: !!user?.studiedToday,
        lastStudyDate: user?.lastStudyDate || null,
    }
}

/** Cómo queda la racha al estudiar hoy (para terminar sin conexión). */
export function projectStreak(before, today = new Date()) {
    if (before.today) return { ...before }
    return { streak: before.streak > 0 ? before.streak + 1 : 1, today: true, lastStudyDate: isoDay(today) }
}

/**
 * Primer día de la racha actual (Date) o null. lastStudyDate es el último día que cuenta (estudiado o cuidado por un
 * chimalli); los días cuidados no suman a la racha, así que se saltan al contar hacia atrás.
 * @param frozen Set de días ISO cuidados por un chimalli (opcional)
 */
export function streakStart(s, frozen = null) {
    if (!s.streak || !s.lastStudyDate) return null
    let d = parseDay(s.lastStudyDate)
    let left = s.streak
    for (let guard = 0; guard < 2000; guard++) {
        if (!frozen?.has?.(isoDay(d))) left--
        if (left <= 0) return d
        d = addDays(d, -1)
    }
    return d
}

// Días estudiados (ISO) de las últimas dos semanas, de cualquier idioma: los días que no son de la racha
// actual se ven con el fuego apagado. null = aún no se cargan (o sin conexión): solo se ve la racha actual.
export const studyDays = ref(null)
// Días que cuidó un chimalli (cuentan en la racha aunque no se estudió): se ven con el escudo
export const frozenDays = ref(new Set())
let studyDaysAt = 0

export async function loadStudyDays(force = false) {
    if (!force && studyDays.value && Date.now() - studyDaysAt < 60_000) return studyDays.value
    try {
        const { streakApi } = await import('../../api/apiClient.js')
        const r = await streakApi.days(14)
        studyDays.value = new Set(Array.isArray(r?.days) ? r.days : [])
        frozenDays.value = new Set(Array.isArray(r?.frozen) ? r.frozen : [])
        studyDaysAt = Date.now()
    } catch {
        /* sin conexión: se queda lo que había */
    }
    return studyDays.value
}

/** Al terminar una lección: hoy cuenta aunque no se haya vuelto a pedir la lista. */
export function markStudiedToday(now = new Date()) {
    const set = new Set(studyDays.value || [])
    set.add(isoDay(now))
    studyDays.value = set
}

/**
 * Los 7 días de la semana actual (domingo a sábado):
 *   done (racha actual, con número) · frozen (de la racha actual, lo cuidó un chimalli: escudo, sin número porque no suma)
 *   off (estudió, pero esa racha ya se apagó: fuego gris)
 *   frozenOff (lo cuidó un chimalli, pero esa racha ya se apagó: escudo gris)
 *   pending (hoy, falta estudiar) · missed (pasó sin estudiar) · future
 * @param studied Set de días ISO estudiados (opcional)
 * @param frozen  Set de días ISO cuidados por un chimalli (opcional)
 */
export function streakWeek(s, now = new Date(), studied = null, frozen = null) {
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate())
    const sunday = addDays(today, -today.getDay())
    const start = streakStart(s, frozen)
    const end = s.lastStudyDate ? parseDay(s.lastStudyDate) : null
    // Número del día en la racha: solo cuentan los estudiados (los cuidados por un chimalli no suman)
    const frozenBefore = (d) => {
        let n = 0
        for (let x = start; x && x <= d; x = addDays(x, 1)) if (frozen?.has?.(isoDay(x))) n++
        return n
    }
    return WEEK_LABELS.map((label, i) => {
        const d = addDays(sunday, i)
        const inRun = start && end && d >= start && d <= end
        const isFrozen = inRun && !!frozen?.has?.(isoDay(d))
        let state = 'future'
        if (inRun) state = isFrozen ? 'frozen' : 'done'
        else if (d.getTime() === today.getTime()) state = 'pending'
        else if (d < today) state = studied?.has?.(isoDay(d)) ? 'off' : frozen?.has?.(isoDay(d)) ? 'frozenOff' : 'missed'
        return {
            label, name: WEEK_NAMES[i], iso: isoDay(d), state,
            n: inRun && !isFrozen ? Math.round((d - start) / 86400000) + 1 - frozenBefore(d) : null,
            isToday: d.getTime() === today.getTime(),
        }
    })
}

/** Reto actual: de la meta anterior a la siguiente. */
export function streakGoal(days) {
    const n = Number(days) || 0
    const next = STREAK_GOALS.find((g) => g > n) ?? Math.ceil((n + 1) / 1000) * 1000
    const prev = [...STREAK_GOALS].reverse().find((g) => g <= n) ?? 0
    return { prev, next, pct: Math.min(100, Math.round((n / next) * 100)) }
}

/** Racha antes y después de la última lección terminada (lo lee CompletionMessage). */
export const lastStreak = ref(null)

/** Cuántas frases hay de cada tipo en los .json de idioma */
export const STREAK_LINES = { lit: 7, done: 4 }

const pick = (list) => list[Math.floor(Math.random() * list.length)]

/** Texto del botón al final de la lección, al azar. */
export function streakButtonText({ lit, after }) {
    if (lit && after.streak === 1) return pick([tr('js.streak.aquiEmpiezaMiRacha'), tr('js.streak.mananaVuelvo'), tr('js.streak.puedoHacerlo'), tr('js.streak.vamosConTodo')])
    if (lit) return pick([tr('js.streak.puedoHacerlo'), tr('js.streak.queNoSeApague'), tr('js.streak.voyPorMas'), tr('js.streak.mananaVuelvo'), tr('js.streak.aSeguirArdiendo'), tr('js.streak.nadieMePara')])
    return pick([tr('js.streak.sigoEncendido'), tr('js.streak.unaMasYListo'), tr('js.streak.vamosBien'), tr('js.streak.puedoHacerlo')])
}

/** Frase bajo el número. */
export function streakMessage({ lit, before, after }) {
    const n = after.streak
    const newTier = streakTier(n).id !== streakTier(before.streak).id && n > 1
    if (lit && newTier) return tr('js.streak.tuRachaSubioDeNivel', [streakTier(n).name.toLowerCase()])
    if (lit && STREAK_GOALS.includes(n)) return tr('js.streak.llegasteA0DiasSeguidos', [n])
    if (lit && n === 1) return tr('js.streak.encendisteTuRachaVuelveManana')
    // Frase al azar para que no salga siempre la misma (js.streak.vivo1..7 / cumplido1..4)
    if (lit) return tr(`js.streak.vivo${1 + Math.floor(Math.random() * STREAK_LINES.lit)}`)
    return tr(`js.streak.cumplido${1 + Math.floor(Math.random() * STREAK_LINES.done)}`)
}
