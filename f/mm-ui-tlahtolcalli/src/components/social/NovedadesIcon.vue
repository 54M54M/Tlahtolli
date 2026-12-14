<template>
    <!-- Ícono de Novedades: carta con corazón (barra de navegación y vista vacía) -->
    <svg :class="cls" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2" stroke-linecap="round"
        stroke-linejoin="round" aria-hidden="true">
        <rect x="3" y="5" width="18" height="14" rx="2" />
        <path d="M3.5 6.5 8 9.6" />
        <path d="M20.5 6.5 16 9.6" />
        <path d="M12 17.4s-3.6-2.1-3.6-4.5a1.9 1.9 0 0 1 3.6-.9 1.9 1.9 0 0 1 3.6.9c0 2.4-3.6 4.5-3.6 4.5z" fill="currentColor" stroke="none" />
    </svg>
</template>

<script setup>
defineProps({ cls: { type: String, default: 'w-5 h-5' } })
</script>
