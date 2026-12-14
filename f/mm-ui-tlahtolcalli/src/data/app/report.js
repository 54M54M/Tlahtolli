import { t as tr } from '../../i18n/index.js'
// Reportar un problema: datos del ejercicio que acompañan al reporte (ReportModal.vue).

const text = v => (v == null ? '' : String(v))
const list = v => (Array.isArray(v) ? v.map(text).filter(Boolean).join(' / ') : text(v))

/**
 * Resume el ejercicio y lo que respondió la persona.
 * @param ex       ejercicio actual (lessonPlan.js o de la BD)
 * @param answer   { selected, text, bankSel } según el tipo de ejercicio
 */
export function exerciseReport(ex = {}, { selected = null, text: typed = '', bankSel = [] } = {}) {
    const options = Array.isArray(ex.options) ? ex.options.map(text) : []
    let userAnswer = ''
    let correctAnswer = ''
    if (ex.type === 'multiple-choice') {
        userAnswer = selected != null ? text(options[selected]) : ''
        correctAnswer = text(options[ex.correctAnswer])
    } else if (ex.type === 'fill-blank') {
        userAnswer = text(typed)
        correctAnswer = list(ex.correctAnswer)
    } else if (ex.type === 'word-bank') {
        const tiles = ex.tiles || []
        userAnswer = bankSel.map(i => tiles[i]).join(' ')
        correctAnswer = list(ex.accepted)
    }
    return {
        exerciseId: ex.id ?? null,
        exerciseType: text(ex.type),
        question: text(ex.question),
        prompt: text(ex.answer || ex.vocabWord),
        options,
        userAnswer,
        correctAnswer,
    }
}

/** Motivos que se pueden marcar; dependen de si la respuesta se tomó como correcta. */
export function reportReasons(isCorrect) {
    return [
        isCorrect
            ? { id: 'no-debio-aceptarse', label: tr('js.report.miRespuestaNoDebioSer') }
            : { id: 'debio-aceptarse', label: tr('js.report.miRespuestaDebioSerAceptada') },
        { id: 'traduccion', label: tr('js.report.laTraduccionOLaRespuesta') },
        { id: 'pista', label: tr('js.report.laPronunciacionOElDesglose') },
        { id: 'imagen', label: tr('js.report.unaImagenNoSeVe') },
        { id: 'otro', label: tr('js.report.algoMasSalioMal') },
    ]
}
