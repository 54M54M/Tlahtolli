<template>
    <!-- Avisos (src/data/account/push.js): se activan por dispositivo; qué avisos y a qué hora es de la cuenta
         (vale en todos sus dispositivos). -->
    <div class="space-y-4">
    <Card class="bg-gray-800 rounded-lg p-4 space-y-3">
        <p v-if="pushState === 'hidden'" class="text-sm text-gray-400">{{ $t('NotificationsPanel.losAvisosNoEstanDisponibles') }}</p>
        <template v-else>
            <Toggle id="pref-reminder" :label="$t('NotificationsPanel.avisosEnEsteDispositivo')" :model-value="reminder.on" confirm
                :disabled="pushBusy || pushState !== 'ok'" @change="toggleReminder"
                :hint="$t('NotificationsPanel.recibeAquiLosAvisosQue')" />

            <div v-if="reminder.on" class="flex justify-end">
                <button type="button" :disabled="pushBusy"
                    class="text-sm px-3 py-1.5 rounded-lg border border-gray-600 hover:border-turquesa disabled:opacity-50"
                    @click="testReminder">{{ $t('NotificationsPanel.probarAviso') }}</button>
            </div>

            <p v-if="pushState === 'ios-install'" class="text-xs text-gray-400">
                {{ $t('NotificationsPanel.enIphoneOIpadPrimero') }}
            </p>
            <p v-else-if="pushState === 'denied'" class="text-xs text-gray-400">
                {{ $t('NotificationsPanel.lasNotificacionesEstanBloqueadasPara') }}
            </p>
            <p v-else-if="pushState === 'unsupported'" class="text-xs text-gray-400">
                {{ $t('NotificationsPanel.esteNavegadorNoPermiteAvisos') }}
            </p>
            <p v-if="pushMsg" class="text-xs" :class="pushErr ? 'text-red-400' : 'text-turquesa'" role="status">{{ pushMsg }}</p>
            <p v-if="pushErr && pushDetail" class="text-[11px] text-gray-500 font-mono break-words">{{ $t('NotificationsPanel.detalle0', [pushDetail]) }}</p>
        </template>
    </Card>

    <!-- Qué avisos recibir (de la cuenta) -->
    <section v-if="pushState !== 'hidden' && prefs">
        <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('NotificationsPanel.queAvisosRecibir') }}</h3>
        <Card class="bg-gray-800 rounded-lg p-4 space-y-4">
            <Toggle id="pref-notify-reminder" :label="$t('NotificationsPanel.recordatorioDiario')" :model-value="prefs.reminder" confirm
                :disabled="prefsBusy" @change="v => savePrefs({ reminder: v })"
                :hint="prefs.remindHour == null
                    ? $t('NotificationsPanel.losDiasQueNoEstudies')
                    : $t('NotificationsPanel.losDiasQueNoEstudies2', [hourLabel(prefs.remindHour)])" />

            <div v-if="prefs.reminder" class="flex items-center justify-between gap-4">
                <label for="pref-remind-hour" class="text-sm">{{ $t('NotificationsPanel.horaDelRecordatorio') }}</label>
                <select id="pref-remind-hour" :value="prefs.remindHour ?? ''" :disabled="prefsBusy"
                    class="bg-gray-700 border border-gray-600 rounded-lg px-3 py-1.5 text-sm"
                    @change="e => savePrefs({ remindHour: e.target.value === '' ? null : Number(e.target.value) })">
                    <option value="">{{ $t('NotificationsPanel.automatica3AlDia') }}</option>
                    <option v-for="h in HOURS" :key="h" :value="h">{{ hourLabel(h) }}</option>
                </select>
            </div>

            <Toggle id="pref-notify-follows" :label="$t('NotificationsPanel.nuevosSeguidores')" :model-value="prefs.follows" confirm
                :disabled="prefsBusy" @change="v => savePrefs({ follows: v })"
                :hint="$t('NotificationsPanel.cuandoAlguienEmpiezaASeguirte')" />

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
import { t as tr } from '../../i18n/index.js'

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
        prefsMsg.value = e?.offline ? tr('js.NotificationsPanel.sinConexionIntentaDeNuevo') : (e?.message || tr('js.NotificationsPanel.noSePudoGuardar'))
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
        pushMsg.value = e?.message || tr('js.NotificationsPanel.noSePudoGuardarIntenta')
        pushDetail.value = e?.detail || ''
        pushState.value = support()
    } finally {
        pushBusy.value = false
    }
}

const toggleReminder = (on) => on
    ? busy(() => enable(), tr('js.NotificationsPanel.listoAquiRecibirasLosAvisos'))
    : busy(() => disable(), tr('js.NotificationsPanel.avisosDesactivadosEnEsteDispositivo'))

const testReminder = () => busy(() => sendTest(), tr('js.NotificationsPanel.enviadoSiNoLoVes'))
</script>
