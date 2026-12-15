<template>
    <!-- Tarjeta «Repasa tus errores» (Tianquiz y Centro de práctica): lleva a views/tianquiz/MistakesReviewView.vue -->
    <router-link :to="to" class="bg-gray-800 rounded-lg flex items-center gap-3 p-4"
        :class="{ 'pointer-events-none opacity-50': !count }" data-tl-sound="card">
        <div class="w-11 h-11 rounded-xl bg-error/15 flex items-center justify-center font-extrabold text-error" aria-hidden="true">↻</div>
        <div class="flex-1">
            <p class="font-semibold">{{ $t('TianquizView.repasaTusErrores') }}</p>
            <p class="text-xs text-gray-400">{{ count ? $t('TianquizView.palabrasQueMasFallas0', [count, reward]) : $t('TianquizView.sinErroresPorRepasar') }}</p>
        </div>
        <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
    </router-link>
</template>

<script setup>
defineProps({
    count: { type: Number, default: 0 },
    reward: { type: Number, default: 3 },
    to: { type: [String, Object], default: '/app/repaso-errores' },
})
</script>
