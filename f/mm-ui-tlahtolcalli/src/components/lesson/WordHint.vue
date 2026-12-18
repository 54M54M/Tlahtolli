<template>
    <!-- Mensaje de ayuda bajo la burbuja del ejercicio, como tooltip: flota encima de las opciones y no las mueve
         (contenedor de alto 0). Se quita al tocarlo o al tocar una palabra subrayada (data/learning/wordHint.js). -->
    <div v-if="show" class="relative h-0">
        <button type="button" @click="markWordHintSeen()"
            class="absolute left-0 top-0 mt-3 z-30 w-full max-w-xs text-left bg-surface-2 border border-line rounded-xl px-4 py-3
                   text-sm leading-snug text-gray-200 shadow-lg">
            <span class="absolute -top-2 left-6 w-4 h-4 rotate-45 bg-surface-2 border-l border-t border-line" aria-hidden="true"></span>
            <span class="relative">{{ $t('ProcessedText.pistaPalabras') }}</span>
        </button>
    </div>
</template>

<script setup>
import { markWordHintSeen } from '../../data/learning/wordHint.js'

defineProps({
    show: { type: Boolean, default: false },
})
</script>
