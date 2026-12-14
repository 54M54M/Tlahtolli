<template>
    <!-- Preferencias de las lecciones: se guardan en este dispositivo (src/data/account/uiPrefs.js y src/data/app/feedback.js) -->
    <div class="space-y-4">
        <section>
            <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('LearningPrefsPanel.enLasLecciones') }}</h3>
            <Card class="bg-gray-800 rounded-lg p-4 space-y-4">
                <Toggle id="pref-sound" :label="$t('LearningPrefsPanel.efectosDeSonido')" :hint="$t('LearningPrefsPanel.alAcertarAlFallarY')" v-model="soundOn" />
                <Toggle v-if="canVibrate" id="pref-vibration" :label="$t('LearningPrefsPanel.vibracion')" :hint="$t('LearningPrefsPanel.unaVibracionCortaConCada')" v-model="vibrationOn" />
                <!-- Probar vibración: si Chrome la acepta y no se siente, el teléfono tiene apagada la Respuesta táctil -->
                <div v-if="canVibrate" class="space-y-2">
                    <p class="text-xs text-gray-400">{{ $t('LearningPrefsPanel.noSientesLaVibracionActiva') }} <span class="text-gray-300">{{ $t('LearningPrefsPanel.respuestaTactil') }}</span> {{ $t('LearningPrefsPanel.enLosAjustesDeSonido') }}</p>
                    <button type="button" @click="probarVibracion"
                        class="border border-turquesa/60 text-turquesa hover:bg-turquesa/10 rounded px-3 py-1.5 text-sm font-semibold">
                        {{ $t('LearningPrefsPanel.probarVibracion') }}
                    </button>
                    <p v-if="vibrationResult" class="text-xs text-gray-400" role="status">{{ vibrationResult }}</p>
                </div>
                <Toggle id="pref-anim" :label="$t('LearningPrefsPanel.animaciones')" :hint="$t('LearningPrefsPanel.apagalasSiTeMareanO')" v-model="animationsOn" />
                <Toggle id="pref-motivation" :label="$t('LearningPrefsPanel.mensajesDeMotivacion')" :hint="$t('LearningPrefsPanel.queBuenOjoImparableY')" v-model="motivationOn" />
                <Toggle id="pref-streak-screen" :label="$t('LearningPrefsPanel.pantallaDeRachaAlTerminar')" :hint="$t('LearningPrefsPanel.laCelebracionCuandoSeEnciende')" v-model="streakScreenOn" />
            </Card>
        </section>

        <section>
            <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('LearningPrefsPanel.diseno') }}</h3>
            <Card class="bg-gray-800 rounded-lg p-4 space-y-4">
                <Toggle id="pref-duo" :label="$t('LearningPrefsPanel.relieve')" :hint="$t('LearningPrefsPanel.botonesOpcionesYFichasCon')" v-model="duoButtons" />
                <!-- Vista previa del diseño elegido -->
                <div class="flex gap-2" aria-hidden="true">
                    <span class="tl-choice px-3 py-2 text-sm">{{ $t('LearningPrefsPanel.opcion') }}</span>
                    <span class="tl-choice is-selected px-3 py-2 text-sm">{{ $t('LearningPrefsPanel.elegida') }}</span>
                    <span class="tl-choice is-correct px-3 py-2 text-sm">{{ $t('LearningPrefsPanel.correcta') }}</span>
                </div>
            </Card>
        </section>
    </div>
</template>

<script setup>
import { ref, watch } from 'vue'
import Card from '../ui/Card.vue'
import Toggle from '../ui/Toggle.vue'
import { duoButtons, animationsOn, motivationOn, streakScreenOn } from '../../data/account/uiPrefs.js'
import { soundOn, vibrationOn, canVibrate, feedback, testVibration } from '../../data/app/feedback.js'
import { t as tr } from '../../i18n/index.js'

const vibrationResult = ref('')
function probarVibracion() {
    vibrationResult.value = {
        ok: '',
        rejected: tr('js.LearningPrefsPanel.elNavegadorNoDejoVibrar'),
        unsupported: tr('js.LearningPrefsPanel.esteNavegadorNoPermiteVibrar'),
    }[testVibration(300)]
}

// Al encender sonido o vibración se escucha / se siente una muestra
watch([soundOn, vibrationOn], ([s, v], [ps, pv]) => { if ((s && !ps) || (v && !pv)) feedback('success') })
</script>
