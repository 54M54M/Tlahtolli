<template>
    <!-- Nivel rápido: confirmación antes de empezar (intro), pantalla al perder las vidas (lost) y
         pantalla sin intentos de hoy (cualquiera de las dos con remaining = 0).
         Mismo diseño que la presentación de la lección de bienvenida. -->
    <div class="fixed inset-0 z-40 bg-surface-0 text-white flex flex-col overflow-y-auto overscroll-contain">
        <div class="flex-1 flex items-center justify-center px-4 py-6">
            <div class="max-w-md w-full text-center space-y-4">
                <img :src="mode === 'lost' || noAttempts ? toch(TOCH_SIN_VIDAS) : toch(TOCH_PREMIO)" alt=""
                    class="mx-auto h-[26dvh] max-h-56 object-contain select-none" draggable="false">
                <p class="text-xs tracking-widest uppercase text-turquesa font-bold">{{ $t('QuickLevelGate.nivelRapido') }}</p>
                <h1 class="text-3xl font-bold font-display">
                    <template v-if="mode === 'lost'">{{ $t('QuickLevelGate.seAcabaronTusVidas') }}</template>
                    <template v-else-if="noAttempts">{{ $t('QuickLevelGate.vuelveManana') }}</template>
                    <template v-else-if="nextLevelNum">{{ $t('QuickLevelGate.superaEstaPruebaParaSaltar', [nextLevelNum]) }}</template>
                    <template v-else>{{ $t('QuickLevelGate.superaLaPrueba') }}</template>
                </h1>
                <!-- Sin intentos de hoy: lo dice en lugar de la explicación -->
                <p v-if="noAttempts" class="text-gray-400">{{ $t('QuickLevelGate.sinIntentos', [max]) }}</p>
                <p v-else class="text-gray-400">{{ $t('QuickLevelGate.explicacion', [exercises, lives]) }}</p>

                <!-- Intentos de hoy
                <p v-if="remaining !== null" class="text-sm font-semibold" :class="remaining > 0 ? 'text-cempasuchil' : 'text-grana'">
                    <template v-if="remaining > 0">{{ $t('QuickLevelGate.teQuedanIntentos', [remaining, max]) }}</template>
                    <template v-else>{{ $t('QuickLevelGate.sinIntentos', [max]) }}</template>
                </p>
                -->
                <!-- Pista: el memorama da un intento más (solo si hoy aún no lo ganó) -->
                <p v-if="showMemoramaTip" class="flex gap-2 items-start text-left text-sm leading-snug rounded-xl px-3 py-2.5
                        bg-cempasuchil/10 border border-cempasuchil/30 text-cempasuchil">
                    <Lightbulb class="w-4 h-4 mt-0.5 shrink-0" aria-hidden="true" />
                    <span>{{ $t('QuickLevelGate.pistaMemorama') }}</span>
                </p>
                <p v-if="error" class="text-sm text-grana">{{ error }}</p>

                <button v-if="mode !== 'lost' && (remaining === null || remaining > 0)" type="button" data-tl-sound="tap" :disabled="busy"
                    @click="$emit('start')"
                    class="w-full bg-turquesa-deep hover:bg-turquesa-deeper disabled:opacity-60 text-white py-4 rounded-lg text-lg font-semibold">
                    {{ $t('QuickLevelGate.empezarAhora') }}
                </button>
                <button type="button" @click="$emit('leave')"
                    class="w-full py-3 text-sm font-bold uppercase tracking-wide text-gray-400 hover:text-white">
                    {{ mode === 'lost' || remaining === 0 ? $t('QuickLevelGate.volverAlNivel') : $t('QuickLevelGate.ahoraNo') }}
                </button>
            </div>
        </div>
    </div>
</template>

<script setup>
import { computed } from 'vue'
import { Lightbulb } from 'lucide-vue-next'
import { toch, TOCH_PREMIO, TOCH_SIN_VIDAS } from '../../data/app/toch.js'

const props = defineProps({
    mode: { type: String, default: 'intro' },        // intro | lost
    nextLevelNum: { type: Number, default: null },
    remaining: { type: Number, default: null },      // intentos que quedan hoy (null = aún no se sabe)
    max: { type: Number, default: 3 },
    exercises: { type: Number, default: 8 },
    lives: { type: Number, default: 3 },
    busy: { type: Boolean, default: false },
    error: { type: String, default: '' },
    bonusEarned: { type: Boolean, default: null },   // hoy ya ganó el intento extra del memorama (null = no se sabe)
})
defineEmits(['start', 'leave'])

/** Ya usó los intentos de hoy (el back respondió 0 o 429). */
const noAttempts = computed(() => props.remaining === 0)
/** Pista del memorama: sin vidas o sin intentos, y solo si hoy aún no ganó el intento extra. */
const showMemoramaTip = computed(() => (props.mode === 'lost' || noAttempts.value) && props.bonusEarned === false)
</script>
