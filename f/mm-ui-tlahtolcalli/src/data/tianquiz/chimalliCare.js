// «Tu chimalli cuidó tu racha»: al abrir la app (Inicio), si un chimalli cuidó algún día que todavía no se ha visto,
// se muestra la vista completa /app/chimalli una sola vez (POST /tianquiz/cuidado/visto al continuar).
import { ref } from 'vue'
import { tianquizApi } from '../../api/apiClient.js'
import { t as tr } from '../../i18n/index.js'

/** { days: [fechas], streak, chimalli, chimalliMax, nextFree } de la última revisión */
export const care = ref(null)
let checked = false

/** Revisa una vez por sesión. @return true si hay que mostrar la vista */
export async function checkCare() {
    if (checked) return false
    checked = true
    try {
        const c = await tianquizApi.care()
        if (c?.days?.length) {
            care.value = c
            return true
        }
    } catch { /* sin conexión: se revisa la próxima vez que se abra la app */ checked = false }
    return false
}

/** Ya la vio. */
export async function markCareSeen() {
    care.value = null
    try { await tianquizApi.careSeen() } catch { /* se vuelve a mostrar la próxima vez */ }
}

/** Texto de los días cuidados: «Ayer no estudiaste» o «No estudiaste 2 días». */
export function careText(days, today = new Date()) {
    const n = days?.length || 0
    if (n === 0) return ''
    if (n === 1) {
        const y = new Date(today.getFullYear(), today.getMonth(), today.getDate() - 1)
        const iso = `${y.getFullYear()}-${String(y.getMonth() + 1).padStart(2, '0')}-${String(y.getDate()).padStart(2, '0')}`
        return days[0] === iso ? tr('js.chimalliCare.ayerNoEstudiaste') : tr('js.chimalliCare.unDiaNoEstudiaste')
    }
    return tr('js.chimalliCare.noEstudiaste0Dias', [n])
}

/** Para pruebas y al cerrar sesión. */
export function resetCare() {
    care.value = null
    checked = false
}
