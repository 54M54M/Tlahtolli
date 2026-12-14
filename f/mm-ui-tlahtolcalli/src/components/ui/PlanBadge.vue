<template>
    <!-- Insignia de apoyo en Ko-fi (Support / Plus). Nada si es free. -->
    <span v-if="plan === 'support' || plan === 'plus'"
        class="inline-flex items-center gap-1 rounded-md px-1.5 py-0.5 text-[10px] font-extrabold tracking-wide uppercase"
        :class="plan === 'plus' ? 'bg-[#f2c14e]/20 text-[#f2c14e]' : 'bg-[#e0607e]/20 text-[#ff9db3]'"
        :title="plan === 'plus' ? $t('PlanBadge.plusTitulo') : $t('PlanBadge.supportTitulo')">
        <span aria-hidden="true">{{ plan === 'plus' ? '☀' : '♥' }}</span>{{ plan === 'plus' ? 'Plus' : 'Support' }}
    </span>
</template>

<script setup>
defineProps({ plan: { type: String, default: 'free' } })
</script>
