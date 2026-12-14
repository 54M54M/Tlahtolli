<template>
    <!-- Puntito rojo de Novedades (src/data/social/socialNotice.js) -->
    <span v-if="show" class="absolute w-2.5 h-2.5 rounded-full bg-error ring-2 ring-surface-0 pointer-events-none" :class="position"
        role="status" :aria-label="label"></span>
</template>

<script setup>
import { computed } from 'vue'
import { notice } from '../../data/social/socialNotice.js'

defineProps({
    show: { type: Boolean, default: false },
    position: { type: String, default: '-top-0.5 -right-0.5' },
})
const label = computed(() => {
    const n = notice.value || {}
    const parts = []
    if (n.requests) parts.push(`${n.requests} ${n.requests === 1 ? 'solicitud' : 'solicitudes'}`)
    if (n.newFollowers) parts.push(`${n.newFollowers} ${n.newFollowers === 1 ? 'seguidor nuevo' : 'seguidores nuevos'}`)
    if (n.invites) parts.push(`${n.invites} ${n.invites === 1 ? 'invitación a racha' : 'invitaciones a racha'}`)
    if (n.highFives) parts.push(`${n.highFives} ${n.highFives === 1 ? 'choque de mano' : 'choques de mano'}`)
    return parts.join(', ') || 'Hay novedades'
})
</script>
