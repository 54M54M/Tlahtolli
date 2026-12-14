<template>
    <!-- Insignia de colaborador: créditos aceptados ligados a la cuenta (ct_credits.user_id) -->
    <div v-if="items?.length" class="flex flex-wrap gap-2">
        <router-link v-for="c in items" :key="c.code" to="/creditos" :title="c.role"
            class="inline-flex items-center gap-1.5 text-xs font-bold px-2.5 py-1 rounded-full bg-cempasuchil/15 text-cempasuchil hover:bg-cempasuchil/25">
            <HeartHandshake class="w-3.5 h-3.5" aria-hidden="true" />
            {{ $t('CollaboratorBadge.colaborador') }}
          <!--span aria-hidden="true">{{ c.flag }}</span-->
          {{ c.name }}
        </router-link>
    </div>
</template>

<script setup>
import { HeartHandshake } from 'lucide-vue-next'

defineProps({
    /** [{ code, name, flag, role }] */
    items: { type: Array, default: () => [] },
})
</script>
