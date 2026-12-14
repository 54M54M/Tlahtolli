<template>
    <!-- Avisos (src/data/account/push.js): se activan por dispositivo; qué avisos y a qué hora es de la cuenta
         (vale en todos sus dispositivos). -->
    <div class="space-y-4">
    <Card class="bg-gray-800 rounded-lg p-4 space-y-3">
        <p v-if="pushState === 'hidden'" class="text-sm text-gray-400">Los avisos no están disponibles por ahora.</p>
        <template v-else>
            <Toggle id="pref-reminder" label="Avisos en este dispositivo" :model-value="reminder.on" confirm
                :disabled="pushBusy || pushState !== 'ok'" @change="toggleReminder"
                hint="Recibe aquí los avisos que elijas abajo. Nunca de noche." />

            <div v-if="reminder.on" class="flex justify-end">
                <button type="button" :disabled="pushBusy"
                    class="text-sm px-3 py-1.5 rounded-lg border border-gray-600 hover:border-turquesa disabled:opacity-50"
                    @click="testReminder">Probar aviso</button>
            </div>

            <p v-if="pushState === 'ios-install'" class="text-xs text-gray-400">
                En iPhone o iPad, primero instala la app: Compartir → «Agregar a inicio», y ábrela desde ahí.
            </p>
            <p v-else-if="pushState === 'denied'" class="text-xs text-gray-400">
                Las notificaciones están bloqueadas para Tlahtolcalli. Actívalas en los ajustes del navegador o del teléfono.
            </p>
            <p v-else-if="pushState === 'unsupported'" class="text-xs text-gray-400">
                Este navegador no permite avisos.
            </p>
            <p v-if="pushMsg" class="text-xs" :class="pushErr ? 'text-red-400' : 'text-turquesa'" role="status">{{ pushMsg }}</p>
            <p v-if="pushErr && pushDetail" class="text-[11px] text-gray-500 font-mono break-words">Detalle: {{ pushDetail }}</p>
        </template>
    </Card>

    <!-- Qué avisos recibir (de la cuenta) -->
    <section v-if="pushState !== 'hidden' && prefs">
        <h3 class="text-sm text-gray-400 mb-2 px-1">Qué avisos recibir</h3>
        <Card class="bg-gray-800 rounded-lg p-4 space-y-4">
            <Toggle id="pref-notify-reminder" label="Recordatorio diario" :model-value="prefs.reminder" confirm
                :disabled="prefsBusy" @change="v => savePrefs({ reminder: v })"
                :hint="prefs.remindHour == null
                    ? 'Los días que no estudies: hasta 3 avisos (9 a. m., 3 p. m. y 8 p. m.).'
                    : `Los días que no estudies: un aviso a las ${hourLabel(prefs.remindHour)}.`" />

            <div v-if="prefs.reminder" class="flex items-center justify-between gap-4">
                <label for="pref-remind-hour" class="text-sm">Hora del recordatorio</label>
                <select id="pref-remind-hour" :value="prefs.remindHour ?? ''" :disabled="prefsBusy"
                    class="bg-gray-700 border border-gray-600 rounded-lg px-3 py-1.5 text-sm"
                    @change="e => savePrefs({ remindHour: e.target.value === '' ? null : Number(e.target.value) })">
                    <option value="">Automática (3 al día)</option>
                    <option v-for="h in HOURS" :key="h" :value="h">{{ hourLabel(h) }}</option>
                </select>
            </div>

            <Toggle id="pref-notify-follows" label="Nuevos seguidores" :model-value="prefs.follows" confirm
                :disabled="prefsBusy" @change="v => savePrefs({ follows: v })"
                hint="Cuando alguien empieza a seguirte o te pide seguirte." />

            <p v-if="prefsMsg" class="text-xs" :class="prefsErr ? 'text-red-400' : 'text-turquesa'" role="status">{{ prefsMsg }}</p>
        </Card>
    </section>
    </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import Card from '../ui/Card.vue'
import Toggle from '../ui/Toggle.vue'
import { reminder, support, serverEnabled, enable, disable, sendTest, syncReminder } from '../../data/account/push.js'
import { pushApi } from '../../api/apiClient.js'
import { HOURS, hourLabel } from '../../data/account/notifyPrefs.js'

// 'hidden' (el servidor no tiene avisos) | 'ok' | 'ios-install' | 'denied' | 'unsupported'
const pushState = ref('hidden')
const pushBusy = ref(false)
const pushMsg = ref('')
const pushDetail = ref('')   // detalle técnico del navegador cuando falla la suscripción
const pushErr = ref(false)

// Qué avisos recibe la cuenta: { reminder, follows, remindHour }
const prefs = ref(null)
const prefsBusy = ref(false)
const prefsMsg = ref('')
const prefsErr = ref(false)

onMounted(async () => {
    if (!(await serverEnabled())) return
    pushState.value = support()
    syncReminder()   // muestra el estado real de este dispositivo
    try {
        prefs.value = await pushApi.prefs()
    } catch {
        /* sin conexión: no se muestran */
    }
})

/** Guarda un cambio (el resto queda igual); el servidor responde las preferencias completas. */
async function savePrefs(change) {
    prefsBusy.value = true
    prefsMsg.value = ''
    try {
        prefs.value = await pushApi.savePrefs({ ...prefs.value, ...change })
        prefsErr.value = false
        prefsMsg.value = 'Guardado.'
    } catch (e) {
        prefsErr.value = true
        prefsMsg.value = e?.offline ? 'Sin conexión. Intenta de nuevo con internet.' : (e?.message || 'No se pudo guardar.')
    } finally {
        prefsBusy.value = false
    }
}

async function busy(fn, ok) {
    pushBusy.value = true
    pushMsg.value = ''
    pushDetail.value = ''
    try {
        await fn()
        pushErr.value = false
        pushMsg.value = ok || ''
    } catch (e) {
        pushErr.value = true
        pushMsg.value = e?.message || 'No se pudo guardar. Intenta de nuevo.'
        pushDetail.value = e?.detail || ''
        pushState.value = support()
    } finally {
        pushBusy.value = false
    }
}

const toggleReminder = (on) => on
    ? busy(() => enable(), 'Listo: aquí recibirás los avisos que elegiste.')
    : busy(() => disable(), 'Avisos desactivados en este dispositivo.')

const testReminder = () => busy(() => sendTest(), 'Enviado. Si no lo ves, revisa que las notificaciones estén permitidas.')
</script>
