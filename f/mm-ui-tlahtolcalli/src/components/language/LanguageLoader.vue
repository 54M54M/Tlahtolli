<template>
    <!-- Cargador (elegir idioma, nivel rápido): Toch leyendo, puntos animados y barra de avance (pasos reales).
         Si tarda más de lo normal (p. ej. el servidor despertando) aparece un aviso. -->
    <div class="w-full max-w-xs px-6 flex flex-col items-center text-center" role="status" aria-live="polite">
        <img :src="toch(TOCH_CARGANDO)" alt="" class="mx-auto h-[26dvh] max-h-56 object-contain mb-5 select-none" draggable="false">
        <p class="text-base font-semibold text-white">
            {{ text }}<span class="inline-block w-6 text-left" aria-hidden="true">{{ '.'.repeat(dots) }}</span>
        </p>
        <div class="mt-4 w-full max-w-[220px] h-2 rounded-full bg-surface-2 overflow-hidden">
            <div class="h-full rounded-full bg-turquesa transition-[width] duration-500 ease-out"
                :style="{ width: Math.round(Math.min(1, Math.max(0, progress)) * 100) + '%' }"></div>
        </div>
        <p v-if="slow" class="mt-4 text-sm text-gray-400 leading-relaxed">{{ $t('LanguageLoader.tardaUnPocoMas') }}</p>
    </div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue'
import { toch, TOCH_CARGANDO } from '../../data/app/toch.js'

defineProps({
    text: { type: String, required: true },
    // Avance de 0 a 1
    progress: { type: Number, default: 0 },
})

const SLOW_MS = 6000
const dots = ref(1)
const slow = ref(false)
let dotsTimer = null
let slowTimer = null

onMounted(() => {
    // . .. ... .... y vuelve a empezar
    dotsTimer = setInterval(() => { dots.value = dots.value % 4 + 1 }, 400)
    slowTimer = setTimeout(() => { slow.value = true }, SLOW_MS)
})

onBeforeUnmount(() => {
    clearInterval(dotsTimer)
    clearTimeout(slowTimer)
})
</script>
