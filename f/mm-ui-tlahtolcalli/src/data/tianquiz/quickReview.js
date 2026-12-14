// src/data/tianquiz/quickReview.js
// Vocabulario para el repaso rápido: el de las últimas lecciones terminadas del idioma actual.
import { getLevels, getUnits, getVocabulary } from '../learning/learning.js'
import { vocabList } from '../learning/lessonPlan.js'

/** Palabras de las últimas `maxUnits` unidades terminadas (lista vacía si aún no termina ninguna). */
export async function loadSeenVocabulary(maxUnits = 6) {
    const levels = (await getLevels()).filter(l => !l.locked).sort((a, b) => a.levelNum - b.levelNum)
    const done = []
    for (const level of levels) {
        const units = await getUnits(level.id)
        units.filter(u => u.completed).forEach(u => done.push(u))
    }
    const recent = done.slice(-maxUnits)
    const lists = await Promise.all(recent.map(u => getVocabulary(u.id, { optional: true }).catch(() => null)))
    return vocabList(lists.filter(Boolean).flatMap(v => vocabList(v)))
}
