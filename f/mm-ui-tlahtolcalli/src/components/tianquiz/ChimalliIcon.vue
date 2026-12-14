<template>
    <!-- Chimalli: escudo con greca y plumas (protector de racha) -->
    <svg :width="size" :height="size" viewBox="0 0 24 24" class="inline-block shrink-0" role="img" aria-label="chimalli"
        :class="{ 'opacity-40 grayscale': muted }">
        <path d="M6.6 18.4 5 22.2M9.6 20 9 23M14.4 20l.6 3M17.4 18.4l1.6 3.8" stroke="#9fcde2" stroke-width="1.7" stroke-linecap="round" />
        <circle cx="12" cy="10.6" r="9" fill="#1f536d" stroke="#5aa9cc" stroke-width="1.7" />
        <circle cx="12" cy="10.6" r="5.9" fill="none" stroke="#9fcde2" stroke-width="1.1" stroke-dasharray="1.8 1.4" />
        <path d="M8.4 12.2h2v-2.4h3.2v-2.2" fill="none" stroke="#e6f6f2" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" />
        <path d="M15.6 9v3.2h-2" fill="none" stroke="#e6f6f2" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" />
    </svg>
</template>

<script setup>
defineProps({
    size: { type: [Number, String], default: 16 },
    /** En gris (espacio vacío) */
    muted: { type: Boolean, default: false },
})
</script>
