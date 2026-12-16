<template>
    <!-- Insignias de apoyo en Ko-fi (Support / Plus). Nada si es free.
         Si tiene las dos activas: la de Support queda solo con el corazón y la de Plus completa. -->
    <span v-if="list.length" class="inline-flex items-center gap-1">
        <span v-if="list.includes('support')"
            class="inline-flex items-center gap-1 rounded-md px-1.5 py-0.5 text-[10px] font-extrabold tracking-wide uppercase bg-[#e0607e]/20 text-[#ff9db3]"
            :title="$t('PlanBadge.supportTitulo')">
            <span aria-hidden="true">♥</span><template v-if="!both">Support</template>
        </span>
        <span v-if="list.includes('plus')"
            class="inline-flex items-center gap-1 rounded-md px-1.5 py-0.5 text-[10px] font-extrabold tracking-wide uppercase bg-[#f2c14e]/20 text-[#f2c14e]"
            :title="$t('PlanBadge.plusTitulo')">
            <span aria-hidden="true">☀</span>Plus
        </span>
    </span>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
    plan: { type: String, default: 'free' },
    // Insignias vigentes del perfil (['support', 'plus']); sin ellas se usa el plan
    badges: { type: Array, default: null },
})

const list = computed(() => {
    if (Array.isArray(props.badges)) return props.badges.filter((b) => b === 'support' || b === 'plus')
    return props.plan === 'support' || props.plan === 'plus' ? [props.plan] : []
})
const both = computed(() => list.value.includes('support') && list.value.includes('plus'))
</script>
