// src/offline/status.js
// Estado compartido de la conexión para la interfaz.

import { ref } from 'vue'

/** true mientras no hay conexión (el navegador lo dice o la API no responde). */
export const offline = ref(typeof navigator !== 'undefined' && navigator.onLine === false)

/** La vista actual necesitaba datos que no estaban guardados: se muestra la pantalla de "Sin conexión". */
export const dataMissing = ref(false)

/** Cambia para volver a montar la vista actual (al regresar la conexión, si le faltaban datos). */
export const viewEpoch = ref(0)

/**
 * Sitio en mantenimiento (MaintenanceScreen.vue): la base no responde (el back contesta 503 con maintenance) o el
 * back está fuera de servicio (rechaza la conexión mientras el sitio sí carga). Se quita al recargar.
 */
export const maintenance = ref(false)

/**
 * Cambio de base en curso (unos minutos): el back solo lee. La app sigue normal, las lecciones se guardan en el
 * teléfono y se envían al terminar (sync.js revisa /health hasta que switching vuelve a false).
 */
export const switching = ref(false)

/** Pendientes por enviar (lecciones y energía hechas sin conexión). */
export const pendingCount = ref(0)
