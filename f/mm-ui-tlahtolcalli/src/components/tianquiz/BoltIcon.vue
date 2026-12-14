<template>
    <!-- Energía (el mismo rayo del encabezado) -->
    <svg :width="size" :height="size" viewBox="0 0 32 32" class="inline-block shrink-0" aria-hidden="true">
        <path d="M26.8,11.5l-12,19C14.7,30.8,14.3,31,14,31c-0.1,0-0.2,0-0.3-0.1c-0.4-0.2-0.7-0.6-0.6-1.1L14.8,17H6c-0.4,0-0.7-0.2-0.9-0.5c-0.2-0.3-0.1-0.7,0.1-1l10-14c0.3-0.4,0.7-0.5,1.1-0.4C16.7,1.2,17,1.6,17,2v8h9c0.4,0,0.7,0.2,0.9,0.5C27,10.8,27,11.2,26.8,11.5z"
            fill="#f2a516" />
    </svg>
</template>

<script setup>
defineProps({ size: { type: [Number, String], default: 16 } })
</script>
