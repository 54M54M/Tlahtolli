// src/api/apiClient.js
// Punto central de comunicación con el backend Spring Boot.
// Toda llamada HTTP de la app pasa por aquí.
// src/api/apiClient.js

import { canCopy, readCopy, saveCopy } from '../offline/copies.js'
import { maintenance, switching } from '../offline/status.js'
import { t as tr, lang } from '../i18n/index.js'
import { backError } from '../i18n/backErrors.js'

const BASE_URL = import.meta.env.VITE_API_URL

// Front de desarrollo (VITE_APP_ENV=dev): el backend le muestra también los cursos en pruebas
// a las cuentas con rol tester o admin. En producción no se manda.
export const IS_DEV_SITE = import.meta.env.VITE_APP_ENV === 'dev'
const ENV_HEADERS = IS_DEV_SITE ? { 'X-Tlahtolcalli-Env': 'dev' } : {}

// ── sesión ──────────────────────────────────────────────────────────────────
// main.js conecta estas funciones con el store de auth (evita importar el store aquí).
let getToken = () => null
let onUnauthorized = () => {}

export function configureAuth({ token, unauthorized } = {}) {
    if (token) getToken = token
    if (unauthorized) onUnauthorized = unauthorized
}

// ── utilidad interna ────────────────────────────────────────────────────────

// Avisa a la interfaz si el servidor respondió o no (evento 'tl:connection', detail: true | false)
let lastConnection = true
function connection(ok) {
    if (ok === lastConnection || typeof window === 'undefined') return
    lastConnection = ok
    window.dispatchEvent(new CustomEvent('tl:connection', { detail: ok }))
}

/** Escritura durante el cambio de base: cuenta como sin conexión (la lección se guarda) con su propio mensaje. */
function switchingError() {
    const err = new Error(tr('js.apiClient.enMantenimientoIntentaEnUnos'))
    err.offline = true
    err.switching = true
    return err
}

async function request(path, options = {}) {
    const url = `${BASE_URL}${path}`
    const token = getToken()
    const { optional, ...fetchOptions } = options // eslint-disable-line no-unused-vars
    const config = {
        ...fetchOptions,
        headers: {
            'Content-Type': 'application/json',
            // Idioma de la app: el back responde logros y glosario en ese idioma
            'X-Tlahtolcalli-Lang': lang(),
            ...ENV_HEADERS,
            ...(token ? { Authorization: `Bearer ${token}` } : {}),
            ...options.headers,
        },
    }

    const method = (options.method || 'GET').toUpperCase()

    // Cambio de base en curso: las escrituras no se mandan (las lecciones se guardan en el teléfono)
    if (switching.value && method !== 'GET') throw switchingError()

    let res
    try {
        res = await fetch(url, config)
    } catch (err) {
        // Sin respuesta del servidor (sin internet)
        connection(false)
        if (method === 'GET') {
            // Si esta consulta ya se había hecho, se usa la última respuesta guardada
            const copy = readCopy(path)
            if (copy) return copy.data
            // Durante el cambio de base, una vista sin datos guardados muestra la pantalla de mantenimiento
            if (switching.value && !options.optional) maintenance.value = true
            // Si no, la vista no tiene con qué mostrarse: OfflineScreen.vue muestra la pantalla completa
            // (options.optional: datos secundarios, p. ej. el panel lateral; si faltan no tapan la vista)
            if (canCopy(path) && !options.optional && typeof window !== 'undefined') {
                window.dispatchEvent(new CustomEvent('tl:data-missing', { detail: path }))
            }
        }
        const offlineErr = new Error(tr('js.apiClient.sinConexion'))
        offlineErr.offline = true
        offlineErr.cause = err
        throw offlineErr
    }
    connection(true)

    // Token vencido o inválido en una ruta protegida → cerrar sesión (excepto el propio login)
    if (res.status === 401 && !path.startsWith('/auth/')) onUnauthorized()

    // Sin contenido
    if (res.status === 204) return null

    // Intentar parsear JSON solo si hay contenido
    const text = await res.text()
    const data = text ? JSON.parse(text) : null

    if (!res.ok) {
        if (res.status === 503 && data?.switching) {   // cambio de base en curso (DatabaseAutoSwitchJob)
            switching.value = true
            throw switchingError()
        }
        if (res.status === 503 && data?.maintenance) maintenance.value = true   // la base no responde
        const message = backError(data?.error ?? data?.message ?? `HTTP ${res.status}`)
        const httpErr = new Error(message)
        httpErr.status = res.status
        throw httpErr
    }

    if (method === 'GET') saveCopy(path, data)
    return data
}

/** Hay sesión (token) para llamar rutas protegidas. */
export function hasSession() {
    return !!getToken()
}

/** El error fue por falta de conexión (no hubo respuesta del servidor). */
export function isOfflineError(err) {
    return err?.offline === true
}

// ── métodos públicos ────────────────────────────────────────────────────────

export const api = {
    get: (path, opts = {}) => request(path, opts),
    post: (path, body) => request(path, { method: 'POST', body: JSON.stringify(body) }),
    put: (path, body) => request(path, { method: 'PUT', body: JSON.stringify(body) }),
    delete: (path) => request(path, { method: 'DELETE' }),
}

function safe(label, fn) {
    return async (...args) => {
        try {
            return await fn(...args)
        } catch (err) {
            console.warn(`[API] ${label}:`, err.message)
            throw err
        }
    }
}

// ── endpoints por dominio ────────────────────────────────────────────────────

export const usersApi = {
    getById: safe('users.getById', (id) => api.get(`/users/${id}`)),
    getByUsername: safe('users.getByUsername', (username) => api.get(`/users/by-username/${username}`)),
    create: safe('users.create', (user) => api.post('/users', user)),
    update: safe('users.update', (id, user) => api.put(`/users/${id}`, user)),
    switchLanguage: safe('users.switchLanguage', (id, langId) => api.put(`/users/${id}/language`, { languageId: langId })),
}

export const authApi = {
    login: safe('auth.login', (username, password) => api.post('/auth/login', { username, password })),
    google: safe('auth.google', (credential) => api.post('/auth/google', { credential })),
    forgotPassword: safe('auth.forgotPassword', (identifier) => api.post('/auth/password/forgot', { identifier })),
    resetPassword: safe('auth.resetPassword', (token, password) => api.post('/auth/password/reset', { token, password })),
}

export const accountApi = {
    get: safe('account.get', () => api.get('/account')),
    usernameAvailable: safe('account.usernameAvailable', (u) => api.get(`/account/username-available?username=${encodeURIComponent(u)}`)),
    updateProfile: safe('account.updateProfile', (data) => api.put('/account/profile', data)),
    changePassword: safe('account.changePassword', (currentPassword, newPassword) => api.put('/account/password', { currentPassword, newPassword })),
    changeEmail: safe('account.changeEmail', (email, password) => api.post('/account/email', { email, password })),
    cancelEmailChange: safe('account.cancelEmailChange', () => api.delete('/account/email')),
    resendVerification: safe('account.resendVerification', () => api.post('/account/email/resend', {})),
    remove: safe('account.remove', (password) => api.post('/account/delete', { password })),
    /** Idioma de la app (es | en): correos y avisos de todos sus dispositivos */
    setLang: safe('account.setLang', (lang) => api.put('/account/lang', { lang })),
    /** «Descargar mis datos»: todo lo que guarda la app de la cuenta (JSON). No se guarda copia sin conexión. */
    exportData: safe('account.exportData', () => api.get('/account/export', { optional: true })),
    /** Mis cursos: [{ id, code, name, nativeName, flag, color, current, unitsCompleted }] */
    courses: safe('account.courses', () => api.get('/account/courses')),
    /** Quitar un idioma (borra su avance); devuelve la lista actualizada */
    removeCourse: safe('account.removeCourse', (languageId) => api.delete(`/account/courses/${languageId}`)),
}

export const emailApi = {
    confirm: safe('email.confirm', (token) => api.post('/auth/email/confirm', { token })),
}

// Perfiles y seguidores (src/components/social, views/social/UserProfileView.vue)
const u = (name) => encodeURIComponent(name)
export const profilesApi = {
    me: safe('profiles.me', () => api.get('/profiles/me')),
    get: safe('profiles.get', (username) => api.get(`/profiles/${u(username)}`)),
    follow: safe('profiles.follow', (username) => api.post(`/profiles/${u(username)}/follow`, {})),
    unfollow: safe('profiles.unfollow', (username) => api.delete(`/profiles/${u(username)}/follow`)),
    followers: safe('profiles.followers', (username, offset = 0) => api.get(`/profiles/${u(username)}/followers?offset=${offset}`)),
    following: safe('profiles.following', (username, offset = 0) => api.get(`/profiles/${u(username)}/following?offset=${offset}`)),
    requests: safe('profiles.requests', () => api.get('/profiles/me/requests')),
    accept: safe('profiles.accept', (username) => api.post(`/profiles/me/requests/${u(username)}`, {})),
    removeFollower: safe('profiles.removeFollower', (username) => api.delete(`/profiles/me/followers/${u(username)}`)),
    setPublic: safe('profiles.setPublic', (profilePublic) => api.put('/profiles/me/privacy', { profilePublic })),
    search: safe('profiles.search', (q) => api.get(`/profiles?q=${encodeURIComponent(q)}`)),
    suggestions: safe('profiles.suggestions', (offset = 0) => api.get(`/profiles/me/suggestions?offset=${offset}`, { optional: true })),
    notice: safe('profiles.notice', () => api.get('/profiles/me/notice', { optional: true })),
    noticeSeen: safe('profiles.noticeSeen', () => api.post('/profiles/me/notice/seen', {})),
    block: safe('profiles.block', (username) => api.post(`/profiles/${u(username)}/block`, {})),
    unblock: safe('profiles.unblock', (username) => api.delete(`/profiles/${u(username)}/block`)),
    blocks: safe('profiles.blocks', () => api.get('/profiles/me/blocks')),
    report: safe('profiles.report', (username, body) => api.post(`/profiles/${u(username)}/report`, body)),
}

// Créditos de los cursos (página pública /creditos)
export const creditsApi = {
    all: safe('credits.all', () => api.get('/credits')),
}

export const languagesApi = {
    getAll: safe('languages.getAll', () => api.get('/languages')),
    getById: safe('languages.getById', (id) => api.get(`/languages/${id}`)),
    // Cursos publicados para la portada (en caché en el back): nombre, familia, descripción y conteos
    resumen: safe('languages.resumen', (lang = 'es') => api.get(`/languages/resumen?lang=${['en', 'pt'].includes(lang) ? lang : 'es'}`)),
}

export const learningApi = {
    getLevels: safe('learning.getLevels', (languageId, userId) => api.get(`/learning/levels?languageId=${languageId}&userId=${userId}`)),
    getUnits: safe('learning.getUnits', (levelId, userId) => api.get(`/learning/levels/${levelId}/units?userId=${userId}`)),
    getExercises: safe('learning.getExercises', (unitId) => api.get(`/learning/units/${unitId}/exercises`)),
    getVocabulary: safe('learning.getVocabulary', (unitId, opts) => api.get(`/learning/units/${unitId}/vocabulary`, opts)),
    getQuick: safe('learning.getQuick', (levelId, count = 8) => api.get(`/learning/levels/${levelId}/quick?count=${count}`)),
    // Nivel rápido: intentos de hoy (GET) y empezar uno (POST, lo cuenta; sin intentos → 429)
    quickAttempts: safe('learning.quickAttempts', (levelId) => api.get(`/learning/levels/${levelId}/quick/intentos`)),
    startQuick: safe('learning.startQuick', (levelId) => api.post(`/learning/levels/${levelId}/quick/intentos`)),
}

export const progressApi = {
    getByUser: safe('progress.getByUser', (userId) => api.get(`/user-progress?userId=${userId}`)),
    getByUserUnit: safe('progress.getByUserUnit', (userId, unitId) => api.get(`/user-progress/user/${userId}/unit/${unitId}`)),
    complete: safe('progress.complete', (payload) => api.post('/user-progress/complete', payload)),
    completeLevel: safe('progress.completeLevel', (payload) => api.post('/user-progress/complete-level', payload)),
    init: safe('progress.init', (userId, firstUnitId) => api.post('/user-progress/init', { userId, firstUnitId })),
    /** Lección de bienvenida terminada: cuenta para la racha. { streak, tomin } */
    welcome: safe('progress.welcome', (userId, languageId) => api.post('/user-progress/welcome', { userId, languageId })),
}

// Días estudiados recientes, en cualquier idioma (semana de la racha, src/data/learning/streak.js)
export const streakApi = {
    days: safe('streak.days', (days = 14) => api.get(`/streak/days?days=${days}`)),
}

// Recordatorio diario (src/data/account/push.js)
export const pushApi = {
    key: safe('push.key', () => api.get('/push/key')),
    subscribe: safe('push.subscribe', (sub) => api.post('/push/subscribe', sub)),
    unsubscribe: safe('push.unsubscribe', (endpoint) => api.post('/push/unsubscribe', { endpoint })),
    status: safe('push.status', (endpoint) => api.post('/push/status', { endpoint })),
    test: safe('push.test', (endpoint) => api.post('/push/test', { endpoint })),
    // Qué avisos recibe la cuenta: { reminder, follows, remindHour }
    prefs: safe('push.prefs', () => api.get('/push/prefs')),
    savePrefs: safe('push.savePrefs', (prefs) => api.put('/push/prefs', prefs)),
}

// Tianquiz: tomīn, chimalli y energía (src/data/tianquiz/tianquiz.js)
export const tianquizApi = {
    get: safe('tianquiz.get', () => api.get('/tianquiz')),
    buy: safe('tianquiz.buy', (item) => api.post('/tianquiz/comprar', { item })),
    repaso: safe('tianquiz.repaso', () => api.post('/tianquiz/repaso', {})),
    // Días que cuidó un chimalli sin verlos todavía: { days, streak, chimalli, chimalliMax, nextFree }
    care: safe('tianquiz.care', () => api.get('/tianquiz/cuidado', { optional: true })),
    careSeen: safe('tianquiz.careSeen', () => api.post('/tianquiz/cuidado/visto', {})),
}

// Planes de apoyo (Ko-fi): { plan: free|support|plus, until, supporter, recoveryMinutes, plusTomin }
export const planApi = {
    get: safe('plan.get', () => api.get('/plan', { optional: true })),
}

// Marcos del perfil (src/data/account/frames.js)
export const framesApi = {
    /** { selected, tomin, frames: [{ id, kind, owned, progress, goal, price, available }] } */
    catalog: safe('frames.catalog', () => api.get('/marcos')),
    select: safe('frames.select', (frame) => api.put('/marcos', { frame })),
    buy: safe('frames.buy', (frame) => api.post('/marcos/comprar', { frame })),
    /** { username (minúsculas): { frame, plan } } */
    of: safe('frames.of', (usernames) => api.get(`/marcos/de?u=${encodeURIComponent(usernames.join(','))}`, { optional: true })),
}

// Repaso de errores (views/tianquiz/MistakesReviewView.vue)
export const mistakesApi = {
    /** [{ word, misses, hits }] */
    list: safe('mistakes.list', () => api.get('/repaso/errores', { optional: true })),
    record: safe('mistakes.record', (misses, hits) => api.post('/repaso/errores', { misses, hits })),
    /** { earned, tomin, left } */
    finish: safe('mistakes.finish', (misses, hits) => api.post('/repaso/errores/terminado', { misses, hits })),
}

// Memorama del Centro de práctica (views/practice/MemoryGameView.vue)
export const memoramaApi = {
    /** { tominEarned, tomin, attemptEarned, tominLeft } */
    finish: safe('memorama.finish', () => api.post('/practica/memorama/terminado')),
}

// Novedades: rachas con amigos y choques de mano (views/social/NovedadesView.vue)
export const novedadesApi = {
    /** { requests, invites, streaks, week, feed, friends } */
    get: safe('novedades.get', () => api.get('/novedades')),
    invitables: safe('novedades.invitables', () => api.get('/novedades/invitables', { optional: true })),
    invite: safe('novedades.invite', (username) => api.post('/novedades/rachas', { username })),
    accept: safe('novedades.accept', (id) => api.post(`/novedades/rachas/${id}/aceptar`, {})),
    remove: safe('novedades.remove', (id) => api.delete(`/novedades/rachas/${id}`)),
    highFive: safe('novedades.highFive', (id) => api.post(`/novedades/eventos/${id}/chocar`, {})),
}

// Tabla de la semana (views/social/WeeklyTableView.vue)
export const leagueApi = {
    /** { start, endsAt, status: member | paused, rows: [{ rank, username, generic, xp, me }], top, bottom, result } */
    get: safe('league.get', () => api.get('/tabla-semana')),
    /** Ya vio su lugar de la semana pasada */
    resultSeen: safe('league.resultSeen', () => api.post('/tabla-semana/resultado-visto', {})),
}

export const reportsApi = {
    send: safe('reports.send', (report) => api.post('/reports', report)),
}

export const energyApi = {
    get: safe('energy.get', (userId) => api.get(`/energy/user/${userId}`)),
    consume: safe('energy.consume', (userId, isCorrect) => api.post(`/energy/user/${userId}/consume`, { isCorrect })),
    set: safe('energy.set', (userId, value) => api.put(`/energy/user/${userId}/set`, { value })),
    // Respuestas contestadas sin conexión, en orden (src/offline/outbox.js)
    sync: safe('energy.sync', (userId, clientId, answers) => api.post(`/energy/user/${userId}/sync`, { clientId, answers })),
}

export const statsApi = {
    getByUser: safe('stats.getByUser', (userId) => api.get(`/user-stats?userId=${userId}`)),
    getByUserLang: safe('stats.getByUserLang', (userId, languageId, opts) => api.get(`/user-stats?userId=${userId}&languageId=${languageId}`, opts)),
}

export const achievementsApi = {
    getWithStatus: safe('achievements.getWithStatus', (userId, languageTag) =>
        api.get(`/user-achievements?userId=${userId}${languageTag ? `&languageTag=${languageTag}` : ''}`)),
    getAll: safe('achievements.getAll', () => api.get('/achievements')),
}

export const historyApi = {
    getByUser: safe('history.getByUser', (userId) => api.get(`/lesson-history?userId=${userId}`)),
}

export const writingApi = {
    getByLanguage: safe('writing.getByLanguage', (languageId) => api.get(`/writing-systems?languageId=${languageId}`)),
    getByType: safe('writing.getByType', (languageId, type) => api.get(`/writing-systems?languageId=${languageId}&type=${type}`)),
}
// ── warm-up ─────────────────────────────────────────────────────────────────
// Despierta el backend (Render free) en cuanto carga la app.
// Fire-and-forget: no bloquea la UI ni muestra errores.
export function warmUpBackend() {
    fetch(`${BASE_URL}/health`, { method: 'GET', cache: 'no-store' })
        .catch(() => { /* backend despertando o caído: el monitor se encarga */ })
}
