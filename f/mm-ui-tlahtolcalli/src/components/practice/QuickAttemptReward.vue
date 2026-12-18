<template>
    <!-- Memorama terminado: ganó un intento extra de nivel rápido (sirve hoy en cualquier nivel).
         Mismo formato que la pantalla del costal (TominReward). Con Animaciones apagadas se ve directo. -->
    <div class="text-center flex flex-col items-center" role="status" aria-live="polite">
        <div class="relative w-60 h-64 flex items-end justify-center" aria-hidden="true">
            <span class="absolute left-10 right-10 top-14 bottom-6 rounded-full blur-2xl bg-grana/30"></span>
            <Heart class="relative w-40 h-40 mb-6 text-grana drop-shadow-xl" :class="{ 'heart-pop': animate }"
                fill="currentColor" :stroke-width="1.2" />
        </div>

        <p class="mt-4 text-6xl font-extrabold font-display leading-none text-grana">+1</p>
        <p class="text-lg font-bold text-grana">{{ $t('QuickAttemptReward.intentoDeNivelRapido') }}</p>
        <p class="mt-2 text-gray-300 text-sm max-w-xs">{{ $t('QuickAttemptReward.ganasteOtraOportunidad') }}</p>

        <div class="w-full max-w-sm mt-5 rounded-xl border border-white/10 bg-gray-900/40 p-3 text-sm text-left space-y-1.5">
            <p class="flex justify-between text-gray-300">
                <span>{{ $t('js.MemoryGameView.memoramaCompleto') }}</span><span class="text-grana font-semibold">+1</span>
            </p>
            <div class="border-t border-line pt-1.5 flex justify-between items-center">
                <span class="font-semibold">{{ $t('QuickAttemptReward.intentosExtraDeHoy') }}</span>
                <span class="flex items-center gap-1 font-bold text-grana"><Heart class="w-4 h-4" fill="currentColor" />1</span>
            </div>
        </div>

        <div class="w-full flex flex-col fixed bottom-0 left-0 right-0 p-4 bg-surface-0 md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0">
            <div class="w-full flex flex-col gap-3 md:flex-row md:max-w-2xl md:mx-auto md:p-[4px]">
                <button type="button" @click="$emit('continue')" data-tl-sound="tap"
                    class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg transition-colors w-full uppercase">
                    {{ $t('TominReward.continuar') }}
                </button>
            </div>
        </div>
        <div class="h-20 md:hidden"></div>
    </div>
</template>

<script setup>
import { onMounted } from 'vue'
import { Heart } from 'lucide-vue-next'
import { animationsOn } from '../../data/account/uiPrefs.js'
import { feedback } from '../../data/app/feedback.js'

defineEmits(['continue'])

const animate = animationsOn.value

onMounted(() => feedback('claim'))
</script>

<style scoped>
/* El corazón aparece y late dos veces */
.heart-pop {
    animation: heart-pop 1.3s cubic-bezier(.2, .9, .3, 1.3) both;
}
@keyframes heart-pop {
    0% { transform: scale(0); opacity: 0; }
    35% { transform: scale(1.15); opacity: 1; }
    50% { transform: scale(.95); }
    65% { transform: scale(1.1); }
    80% { transform: scale(.98); }
    100% { transform: scale(1); }
}
</style>
