<template>
    <!-- Tomīn: grano de cacao (la moneda de la app). Se ve igual en todos los idiomas. -->
    <svg :width="size" :height="size" viewBox="0 0 24 24" class="inline-block shrink-0" role="img" aria-label="tomīn">
        <ellipse cx="12" cy="12" rx="6.2" ry="9.6" transform="rotate(28 12 12)" fill="#c98a4b" />
        <ellipse cx="12" cy="12" rx="6.2" ry="9.6" transform="rotate(28 12 12)" fill="none" stroke="#6e3f1d" stroke-width="1.1" />
        <path d="M7.6 4.6c3.2 2.6 5.6 8.6 8.8 14.8" fill="none" stroke="#6e3f1d" stroke-width="1.3" stroke-linecap="round" />
        <path d="M9.2 7.4c-.6 1.6-.4 3.2.4 4.4" fill="none" stroke="#f0c48f" stroke-width="1" stroke-linecap="round" opacity=".8" />
    </svg>
</template>

<script setup>
defineProps({ size: { type: [Number, String], default: 16 } })
</script>
