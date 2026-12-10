<template>
    <!-- Recordatorio diario (src/data/account/push.js): de la cuenta (todos los idiomas), se activa por dispositivo.
         Los avisos de seguidores llegan al mismo dispositivo cuando el recordatorio está activo. -->
    <Card class="bg-gray-800 rounded-lg p-4 space-y-3">
        <p v-if="pushState === 'hidden'" class="text-sm text-gray-400">Los avisos no están disponibles por ahora.</p>
        <template v-else>
            <Toggle id="pref-reminder" label="Avisos en este dispositivo" :model-value="reminder.on" confirm
                :disabled="pushBusy || pushState !== 'ok'" @change="toggleReminder"
                hint="Recordatorio diario: hasta 3 avisos (9 a. m., 3 p. m. y 8 p. m.) los días que no estudies. También te avisa cuando alguien te sigue. Nunca de noche." />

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
</template>

<script setup>
import { onMounted, ref } from 'vue'
import Card from '../ui/Card.vue'
import Toggle from '../ui/Toggle.vue'
import { reminder, support, serverEnabled, enable, disable, sendTest, syncReminder } from '../../data/account/push.js'

// 'hidden' (el servidor no tiene avisos) | 'ok' | 'ios-install' | 'denied' | 'unsupported'
const pushState = ref('hidden')
const pushBusy = ref(false)
const pushMsg = ref('')
const pushDetail = ref('')   // detalle técnico del navegador cuando falla la suscripción
const pushErr = ref(false)

onMounted(async () => {
    if (!(await serverEnabled())) return
    pushState.value = support()
    syncReminder()   // muestra el estado real de este dispositivo
})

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
    ? busy(() => enable(), 'Listo: si un día no has estudiado, te mandamos un aviso.')
    : busy(() => disable(), 'Avisos desactivados en este dispositivo.')

const testReminder = () => busy(() => sendTest(), 'Enviado. Si no lo ves, revisa que las notificaciones estén permitidas.')
</script>
