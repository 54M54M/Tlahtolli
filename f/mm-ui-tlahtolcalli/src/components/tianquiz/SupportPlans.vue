<template>
    <!-- «Apoya el proyecto»: Support (aporte) y Plus (membresía mensual) en Ko-fi. Se activan solos con el correo de la
         cuenta (webhook de Ko-fi → PlanService en el back). Las lecciones son iguales para todos. -->
    <section id="apoyo" class="scroll-mt-20">
        <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('SupportPlans.apoyaElProyecto') }}</h3>

        <div v-if="plan && plan.plan !== 'free'" class="mb-2 rounded-lg p-3 text-sm flex items-center gap-2"
            :class="plan.plan === 'plus' ? 'bg-[#f2c14e]/10 border border-[#f2c14e]/40' : 'bg-[#e0607e]/10 border border-[#e0607e]/40'" role="status">
            <PlanBadge :plan="plan.plan" />
            <span class="flex-1">{{ $t('SupportPlans.activoHasta0', [until]) }}</span>
        </div>

        <div class="space-y-2">
            <a :href="url" target="_blank" rel="noopener" class="block rounded-lg p-4 border no-underline text-white bg-[#e0607e]/10 border-[#e0607e]/40 hover:bg-[#e0607e]/15">
                <div class="flex items-center gap-3">
                    <UserAvatar :name="username" :size="56" frame="corazon" />
                    <div class="flex-1 min-w-0">
                        <span class="text-[10px] font-extrabold px-1.5 py-0.5 rounded bg-[#e0607e]/20 text-[#ff9db3] uppercase">Support</span>
                        <p class="font-extrabold mt-1">{{ $t('SupportPlans.unAporteEnKoFi') }}</p>
                        <ul class="text-xs text-gray-300 mt-1 space-y-0.5">
                            <li>· {{ $t('SupportPlans.energiaMasRapida0', [supportMinutes]) }}</li>
                            <li>· {{ $t('SupportPlans.marcoCorazonEInsignia') }}</li>
                        </ul>
                    </div>
                </div>
            </a>
            <a :href="url" target="_blank" rel="noopener" class="block rounded-lg p-4 border no-underline text-white bg-[#f2c14e]/10 border-[#f2c14e]/40 hover:bg-[#f2c14e]/15">
                <div class="flex items-center gap-3">
                    <UserAvatar :name="username" :size="56" frame="tonatiuh" />
                    <div class="flex-1 min-w-0">
                        <span class="text-[10px] font-extrabold px-1.5 py-0.5 rounded bg-[#f2c14e]/20 text-[#f2c14e] uppercase">Plus</span>
                        <p class="font-extrabold mt-1">{{ $t('SupportPlans.apoyoMensual') }}</p>
                        <ul class="text-xs text-gray-300 mt-1 space-y-0.5">
                            <li>· {{ $t('SupportPlans.energiaIlimitada') }}</li>
                            <li>· {{ $t('SupportPlans.tominDiarios0', [plusTomin]) }}</li>
                            <li>· {{ $t('SupportPlans.marcoTonatiuhEInsignia') }}</li>
                        </ul>
                    </div>
                </div>
            </a>
        </div>
        <p class="text-xs text-gray-400 mt-2 px-1">{{ $t('SupportPlans.usaElMismoCorreo0', [email]) }}</p>
        <p class="text-xs text-gray-500 mt-1 px-1">{{ $t('SupportPlans.lasLeccionesSonGratis') }}</p>
    </section>
</template>

<script setup>
import { computed } from 'vue'
import UserAvatar from '../ui/UserAvatar.vue'
import PlanBadge from '../ui/PlanBadge.vue'
import { KOFI_URL } from '../../data/app/support.js'
import { dateLocale } from '../../i18n/index.js'

const props = defineProps({
    /** { plan, until, supporter, recoveryMinutes, plusTomin } (GET /api/tianquiz → plan) */
    plan: { type: Object, default: null },
    username: { type: String, default: '' },
    email: { type: String, default: '' },
    /** Minutos por punto con Support (para el texto) */
    supportMinutes: { type: Number, default: 10 },
})

const url = KOFI_URL
const plusTomin = computed(() => props.plan?.plusTomin ?? 10)
const until = computed(() => (props.plan?.until
    ? new Date(props.plan.until).toLocaleDateString(dateLocale(), { day: 'numeric', month: 'long', year: 'numeric' })
    : ''))
</script>
