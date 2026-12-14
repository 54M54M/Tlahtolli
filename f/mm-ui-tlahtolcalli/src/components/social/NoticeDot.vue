<template>
    <!-- Puntito rojo de Novedades (src/data/social/socialNotice.js) -->
    <span v-if="show" class="absolute w-2.5 h-2.5 rounded-full bg-error ring-2 ring-surface-0 pointer-events-none" :class="position"
        role="status" :aria-label="label"></span>
</template>

<script setup>
import { computed } from 'vue'
import { notice } from '../../data/social/socialNotice.js'
import { t as tr } from '../../i18n/index.js'

defineProps({
    show: { type: Boolean, default: false },
    position: { type: String, default: '-top-0.5 -right-0.5' },
})
const label = computed(() => {
    const n = notice.value || {}
    const parts = []
    if (n.requests) parts.push(tr('js.NoticeDot.solicitudes', { n: n.requests }, n.requests))
    if (n.newFollowers) parts.push(tr('js.NoticeDot.seguidores', { n: n.newFollowers }, n.newFollowers))
    if (n.invites) parts.push(tr('js.NoticeDot.invitaciones', { n: n.invites }, n.invites))
    if (n.highFives) parts.push(tr('js.NoticeDot.choques', { n: n.highFives }, n.highFives))
    return parts.join(', ') || tr('js.NoticeDot.hayNovedades')
})
</script>
