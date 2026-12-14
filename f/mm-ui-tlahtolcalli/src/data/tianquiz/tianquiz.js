// src/data/tianquiz/tianquiz.js
// Tianquiz (de tianquiztli): tomīn, chimalli y energía. El servidor guarda todo (TominService / TianquizService);
// aquí solo se guarda lo último que respondió, para pintarlo al instante.
//   tomīn    → moneda que solo se gana jugando (lecciones, niveles rápidos, retos de racha)
//   chimalli → protector de racha: hasta 2, uno gratis cada lunes; cuida un día sin estudiar
import { ref } from 'vue'
import { tianquizApi } from '../../api/apiClient.js'
import { useEnergyStore } from '../../stores/energy.js'
import { dateLocale } from '../../i18n/index.js'

export const TOMIN = 'tomīn'

/** Estado del Tianquiz (null = aún no se carga). */
export const tianquiz = ref(null)

/** Tomīn ganados en la última lección (pantalla del costal, CompletionMessage). null si no hubo. */
export const lastTomin = ref(null)

let loadedAt = 0

export async function loadTianquiz(force = false) {
    if (!force && tianquiz.value && Date.now() - loadedAt < 30_000) return tianquiz.value
    const r = await tianquizApi.get()
    apply(r)
    return tianquiz.value
}

function apply(r) {
    if (!r) return
    const { energy, ...state } = r
    tianquiz.value = state
    loadedAt = Date.now()
    if (energy) useEnergyStore().applyServer(energy)
}

/** Compra: chimalli · energia1 · energia3. Lanza Error con el mensaje del servidor si no se puede. */
export async function buy(item) {
    apply(await tianquizApi.buy(item))
    return tianquiz.value
}

/** Repaso rápido terminado: el servidor regala energía. */
export async function finishQuickReview() {
    apply(await tianquizApi.repaso())
    return tianquiz.value
}

/** Guarda el saldo que vino con una lección terminada (sin pedir el Tianquiz otra vez). */
export function setBalance(balance) {
    if (tianquiz.value && Number.isFinite(balance)) tianquiz.value = { ...tianquiz.value, tomin: balance }
}

/** Al cerrar sesión. */
export function resetTianquiz() {
    tianquiz.value = null
    lastTomin.value = null
    loadedAt = 0
}

/** "lunes 14 de dic." para el siguiente chimalli gratis. */
export function nextFreeLabel(iso) {
    if (!iso) return ''
    const [y, m, d] = String(iso).split('-').map(Number)
    return new Date(y, m - 1, d).toLocaleDateString(dateLocale(), { weekday: 'long', day: 'numeric', month: 'short' })
}
