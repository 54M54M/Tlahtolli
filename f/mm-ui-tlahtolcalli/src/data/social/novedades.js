import { t as tr } from '../../i18n/index.js'
// Textos de la vista Novedades (views/social/NovedadesView.vue). Funciones puras: se prueban en tests/unit.

const MEDALS = ['🥇', '🥈', '🥉']

/** 🥇🥈🥉 para los tres primeros lugares; el número para los demás. */
export function medal(rank) {
    return MEDALS[rank - 1] || String(rank)
}

/** «hace 5 min», «hace 2 h», «ayer», «hace 3 d». */
export function ago(iso, now = Date.now()) {
    const t = Date.parse(iso)
    if (Number.isNaN(t)) return ''
    const min = Math.max(0, Math.floor((now - t) / 60000))
    if (min < 1) return 'ahora'
    if (min < 60) return `hace ${min} min`
    const h = Math.floor(min / 60)
    if (h < 24) return `hace ${h} h`
    const d = Math.floor(h / 24)
    return d === 1 ? 'ayer' : `hace ${d} d`
}

/** Cuánto falta para que se reinicie la tabla de la semana (lunes 00:00): «Termina en 2 d 5 h». */
export function endsIn(iso, now = Date.now()) {
    const t = Date.parse(iso)
    if (Number.isNaN(t)) return ''
    const min = Math.max(0, Math.floor((t - now) / 60000))
    const d = Math.floor(min / 1440)
    const h = Math.floor((min % 1440) / 60)
    if (d > 0) return tr('js.novedades.terminaEn0D1', [d, h])
    if (h > 0) return tr('js.novedades.terminaEn0H', [h])
    return tr('js.novedades.terminaEn0Min', [Math.max(1, min)])
}

/**
 * Qué hizo (sin el usuario): «subió al nivel 6», «cumplió una racha de 30 días 🔥», «desbloqueó «X»», «quedó en 2.º lugar
 * de su tabla de la semana 🥈», «terminó su primera lección de Tének», «sacó un perfecto en «Saludos» de Tének».
 */
export function what(e) {
    if (e.kind === 'level') return tr('js.novedades.subioAlNivel0', [e.value])
    if (e.kind === 'streak') return tr('js.novedades.cumplioUnaRachaDe0', [e.value])
    if (e.kind === 'achievement') return tr('js.novedades.desbloqueo01', [stripIcon(e.label), icon(e.label)])
    if (e.kind === 'podium' && e.value >= 1 && e.value <= 3) return tr(`js.novedades.quedoEnLugar${e.value}`)
    if (e.kind === 'first_lesson') return tr('js.novedades.terminoSuPrimeraLeccionDe0', [e.language || ''])
    if (e.kind === 'perfect') return tr('js.novedades.sacoUnPerfectoEn01', [e.label || '', e.language || ''])
    return ''
}

/** Texto completo de un renglón de «De tus amigos» (sin el @usuario, que va en negritas). */
export function feedText(item) {
    if (item.type === 'highfive') return item.kind ? tr('js.novedades.teChocoLaManoPor', [mine(item)]) : tr('js.novedades.teChocoLaMano')
    if (item.type === 'follow') return tr('js.novedades.empezoASeguirte')
    return what(item)
}

/** Lo que yo hice, en segunda persona (para «te chocó la mano por …»). */
function mine(e) {
    if (e.kind === 'level') return tr('js.novedades.subirAlNivel0', [e.value])
    if (e.kind === 'streak') return tr('js.novedades.tuRachaDe0Dias', [e.value])
    if (e.kind === 'achievement') return `«${stripIcon(e.label)}»`
    if (e.kind === 'podium' && e.value >= 1 && e.value <= 3) return tr(`js.novedades.tuLugar${e.value}`)
    if (e.kind === 'first_lesson') return tr('js.novedades.tuPrimeraLeccionDe0', [e.language || ''])
    if (e.kind === 'perfect') return tr('js.novedades.tuPerfectoEn0', [e.label || ''])
    return tr('js.novedades.tuAvance')
}

// La etiqueta de un logro llega como «📚 Vocabulario Básico»: el ícono va al final
function splitIcon(label) {
    const s = String(label || '').trim()
    const m = s.match(/^(\S+)\s+(.+)$/)
    if (m && !/[\p{L}\p{N}]/u.test(m[1])) return { icon: m[1], text: m[2] }
    return { icon: '', text: s }
}
function stripIcon(label) { return splitIcon(label).text }
function icon(label) { const i = splitIcon(label).icon; return i ? ` ${i}` : '' }

/** Estado de hoy de una racha con amigo: { text, done }. */
export function streakToday(s) {
    if (s.status === 'pending') return { text: tr('js.novedades.esperandoAQueAcepte'), done: false }
    if (s.meToday && s.friendToday) return { text: tr('js.novedades.hoyYaEstudiaronLosDos'), done: true }
    if (s.meToday) return { text: tr('js.novedades.hoyTuFaltaTuAmigo'), done: false }
    if (s.friendToday) return { text: tr('js.novedades.hoyTuAmigoFaltasTu'), done: false }
    return { text: tr('js.novedades.hoyFaltanLosDos'), done: false }
}

/** ¿Hay algo en la vista? (si no, se muestra «Aún no hay novedades»). */
export function isEmpty(data) {
    if (!data) return true
    return !data.friends && !data.requests?.length && !data.invites?.length && !data.streaks?.length && !data.feed?.length
}
