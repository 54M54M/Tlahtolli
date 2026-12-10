<template>
    <!-- Preferencias de las lecciones: se guardan en este dispositivo (src/data/account/uiPrefs.js y src/data/app/feedback.js) -->
    <div class="space-y-4">
        <section>
            <h3 class="text-sm text-gray-400 mb-2 px-1">En las lecciones</h3>
            <Card class="bg-gray-800 rounded-lg p-4 space-y-4">
                <Toggle id="pref-sound" label="Efectos de sonido" hint="Al acertar, al fallar y al tocar una opción." v-model="soundOn" />
                <Toggle v-if="canVibrate" id="pref-vibration" label="Vibración" hint="Una vibración corta con cada respuesta." v-model="vibrationOn" />
                <!-- Probar vibración: dice si Chrome aceptó la orden (si la aceptó y no vibra, la bloquea el teléfono) -->
                <div v-if="canVibrate" class="flex items-center justify-between gap-4">
                    <p class="text-xs text-gray-400 min-w-0" role="status">{{ vibrationResult || '¿No sientes la vibración? Pruébala aquí.' }}</p>
                    <button type="button" @click="probarVibracion"
                        class="shrink-0 border border-turquesa/60 text-turquesa hover:bg-turquesa/10 rounded px-3 py-1.5 text-sm font-semibold">
                        Probar vibración
                    </button>
                </div>
                <Toggle id="pref-anim" label="Animaciones" hint="Apágalas si te marean o si tu teléfono va lento." v-model="animationsOn" />
                <Toggle id="pref-motivation" label="Mensajes de motivación" hint="«¡Que buen ojo!», «¡Imparable!» y otros ánimos." v-model="motivationOn" />
                <Toggle id="pref-streak-screen" label="Pantalla de racha al terminar" hint="La celebración cuando se enciende tu racha del día." v-model="streakScreenOn" />
            </Card>
        </section>

        <section>
            <h3 class="text-sm text-gray-400 mb-2 px-1">Diseño</h3>
            <Card class="bg-gray-800 rounded-lg p-4 space-y-4">
                <Toggle id="pref-duo" label="Relieve" hint="Botones, opciones y fichas con borde inferior." v-model="duoButtons" />
                <!-- Vista previa del diseño elegido -->
                <div class="flex gap-2" aria-hidden="true">
                    <span class="tl-choice px-3 py-2 text-sm">Opción</span>
                    <span class="tl-choice is-selected px-3 py-2 text-sm">Elegida</span>
                    <span class="tl-choice is-correct px-3 py-2 text-sm">Correcta</span>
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
import { soundOn, vibrationOn, canVibrate, feedback, testVibration, deviceInfo } from '../../data/app/feedback.js'

const vibrationResult = ref('')
function probarVibracion() {
    const r = testVibration()
    vibrationResult.value = {
        ok: 'Chrome aceptó la vibración. Si no la sentiste, la está bloqueando el teléfono (revisa modo silencio y respuesta háptica).',
        rejected: 'Chrome rechazó la vibración. Toca otra vez; si sigue, Chrome la tiene bloqueada en este teléfono.',
        unsupported: 'Este navegador no permite vibrar.',
    }[r] + ` (${deviceInfo()})`
}

// Al encender sonido o vibración se escucha / se siente una muestra
watch([soundOn, vibrationOn], ([s, v], [ps, pv]) => { if ((s && !ps) || (v && !pv)) feedback('success') })
</script>
