import { progressApi, isOfflineError } from './apiClient.js'
import { offline, switching } from '../offline/status.js'
import { newClientId, queueLesson } from '../offline/outbox.js'
import { useAuthStore } from '../stores/auth.js'
import { useEnergyStore } from '../stores/energy.js'
import { getExercises, getVocabulary, getLevels, getUnits, findUnitWithLevel, invalidateAfterLesson } from '../data/learning/learning.js'
import { invalidateStats } from '../data/learning/stats.js'
import { streakSnapshot, projectStreak, lastStreak, markStudiedToday } from '../data/learning/streak.js'
import { invalidateAchievements } from '../data/learning/achievements.js'
import { lastTomin, setBalance } from '../data/tianquiz/tianquiz.js'

/**
 * Carga los datos de una lección dado el unitId.
 * Devuelve { currentUnit, currentLevel, currentExercises, vocabulary, reviewVocabulary }
 */
export async function loadLessonData(unitId) {
    const [exercises, vocabulary, { unit, level }] = await Promise.all([
        getExercises(unitId),
        getVocabulary(unitId),
        findUnitWithLevel(unitId),
    ])
    const { review: reviewVocabulary, extra: extraVocabulary } = await loadReviewVocabulary(unit, level)
    return { currentUnit: unit, currentLevel: level, currentExercises: exercises, vocabulary, reviewVocabulary, extraVocabulary }
}

/**
 * Vocabulario para la lección (src/data/learning/lessonPlan.js):
 *   review → ya visto, para repasarlo: el de las unidades anteriores del mismo nivel; si es la primera unidad
 *            del nivel, el de las 2 últimas unidades del nivel anterior.
 *   extra  → el de las demás unidades del nivel, solo para completar las opciones a 4.
 * Es opcional: si algo falla (p. ej. sin conexión) la lección sigue sin repaso.
 */
async function loadReviewVocabulary(unit, level) {
    const none = { review: [], extra: [] }
    if (!unit?.id || !level?.id) return none
    const flat = lists => lists.filter(Boolean).flatMap(v => Array.isArray(v)
        ? v
        : Object.entries(v).map(([word, e]) => ({ word, ...(e || {}) })))
    const vocabOf = list => Promise.all(list.map(u => getVocabulary(u.id, { optional: true }).catch(() => null)))
    try {
        const units = await getUnits(level.id)
        const num = u => u.unitNum ?? u.unit_num ?? 0
        let previous = units.filter(u => num(u) < num(unit))
        if (!previous.length) {
            const levels = await getLevels()
            const lnum = l => l.levelNum ?? l.level_num ?? 0
            const prevLevel = levels.filter(l => lnum(l) < lnum(level)).sort((a, b) => lnum(b) - lnum(a))[0]
            if (prevLevel) previous = (await getUnits(prevLevel.id)).sort((a, b) => num(b) - num(a)).slice(0, 2)
        }
        const reviewUnits = previous.slice(-5)
        const otherUnits = units.filter(u => u.id !== unit.id && !reviewUnits.some(r => r.id === u.id))
        const [review, extra] = await Promise.all([vocabOf(reviewUnits), vocabOf(otherUnits)])
        return { review: flat(review), extra: flat(extra) }
    } catch {
        return none
    }
}

/**
 * Registra la lección completada en el backend e invalida toda la caché
 * relacionada en un solo lugar.
 * Sin conexión: la guarda en el teléfono (outbox) y devuelve { offline: true }; se envía al reconectar.
 */
export async function completeLesson({
    unitId, levelId, performance, earnedExp,
    correctAns, totalExerc, timeSeconds,
}) {
    const auth = useAuthStore()
    return sendCompletion({
        userId: auth.user?.id || 1,
        unitId: Number(unitId),
        languageId: auth.selectedLangId,
        performance,
        earnedExp,
        correctAns,
        totalExerc,
        timeSeconds,
    }, levelId)
}

/**
 * Registra un QuickLevel completado. Misma invalidación que completeLesson:
 * el nivel actual cambia y el siguiente puede desbloquearse.
 */
export async function completeQuickLevel({
    levelId, performance, earnedExp,
    correctAns, totalExerc, timeSeconds,
}) {
    const auth = useAuthStore()
    return sendCompletion({
        userId: auth.user?.id || 1,
        levelId: Number(levelId),
        unitId: null,
        languageId: auth.selectedLangId,
        performance,
        earnedExp,
        correctAns,
        totalExerc,
        timeSeconds,
    }, levelId)
}

async function sendCompletion(data, levelId) {
    const auth = useAuthStore()
    // clientId: si el envío se repite (reintento), el servidor lo cuenta una sola vez.
    // completedAt: el día que cuenta es cuando la terminó, aunque se envíe horas después.
    const payload = { ...data, clientId: newClientId(), completedAt: new Date().toISOString() }

    // Racha antes de terminar: el final de la lección anima el fuego si hoy se encendió
    const before = streakSnapshot(auth.user)
    lastStreak.value = null
    lastTomin.value = null

    const saveForLater = () => {
        queueLesson(payload.userId, payload)
        const after = projectStreak(before)
        lastStreak.value = { before, after, lit: !before.today, offline: true }
        markStudiedToday()
        return {
            offline: true,
            xpEarned: payload.earnedExp,
            wasAlreadyCompleted: false,
            perfectLesson: false,
            nextUnitId: null,
            nextLevelUnlocked: false,
            newAchievements: 0,
        }
    }

    if (offline.value || switching.value) return saveForLater()

    let result
    try {
        result = await progressApi.complete(payload)
    } catch (err) {
        // Sin conexión o servidor caído (Render despertando): se guarda y se reintenta después
        if (isOfflineError(err) || err?.status >= 500) return saveForLater()
        throw err
    }

    // Tomīn ganados (pantalla del costal); sin conexión se pagan al sincronizar
    if (result?.tomin) {
        lastTomin.value = result.tomin
        setBalance(result.tomin.balance)
    }

    await auth.refreshUser()
    // Si no se pudo releer el usuario, se calcula aquí (terminar una lección siempre cuenta el día de hoy)
    const after = auth.user?.studiedToday ? streakSnapshot(auth.user) : projectStreak(before)
    lastStreak.value = { before, after, lit: !before.today, offline: false }
    markStudiedToday()

    // Invalidación centralizada: un solo lugar decide qué caché limpiar
    invalidateAfterLesson(levelId)
    invalidateStats(auth.selectedLangId)
    invalidateAchievements(auth.selectedLanguage)

    return result
}

export async function consumeEnergy(isCorrect) {
    return useEnergyStore().consumeForExercise(isCorrect)
}