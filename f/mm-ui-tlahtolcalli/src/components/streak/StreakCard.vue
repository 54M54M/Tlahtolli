<template>
    <!-- Racha en Estadísticas: fuego grande, semana, reto y récord.
         Gris mientras hoy no se haya hecho una lección (la racha sigue, pero falta el día de hoy). -->
    <section class="mb-4 rounded-lg bg-gray-800 shadow-md overflow-hidden" aria-labelledby="streak-card-title">
        <div class="relative px-4 pt-4 pb-5 text-center" :style="heroStyle">
            <h3 id="streak-card-title" class="text-left font-bold">{{ $t('StreakCard.racha') }}</h3>

            <div class="mt-2 flex justify-center" :class="{ 'streak-card-flicker': lit }">
                <StreakFlame :days="s.streak" :muted="!lit" :size="76" />
            </div>
            <p class="mt-1 text-5xl font-extrabold leading-none font-display" :class="lit ? tier.text : 'text-gray-400'">
                {{ s.streak }}
            </p>
            <p class="mt-1 text-sm font-semibold" :class="lit ? tier.text : 'text-gray-400'">
                {{ s.streak === 1 ? $t('StreakCard.diaDeRacha') : $t('StreakCard.diasDeRacha') }}
            </p>
            <p class="mt-2 text-xs text-gray-300">{{ hint }}</p>
        </div>

        <div class="px-4 pb-4 space-y-4">
            <div class="rounded-xl border border-white/10 bg-gray-900/40 p-3">
                <StreakWeek :s="s" />
            </div>

            <!-- Chimalli: protectores guardados; lleva al Tianquiz -->
            <router-link v-if="shop" to="/app/tianquiz" data-tl-sound="card"
                class="tl-raise rounded-xl border border-azul-maya/30 bg-azul-maya/10 p-3 flex items-center gap-3">
                <ChimalliIcon :size="36" />
                <div class="flex-1 text-sm min-w-0">
                    <p class="font-semibold text-azul-maya">{{ $t('StreakCard.chimalli0De1', [shop.chimalli, shop.chimalliMax]) }}</p>
                    <p class="text-xs text-gray-300">{{ chimalliHint }}</p>
                </div>
                <span class="text-azul-maya text-xl leading-none" aria-hidden="true">›</span>
            </router-link>

            <!-- Reto: la siguiente meta -->
            <div>
                <h4 class="text-sm font-bold mb-2">{{ $t('StreakCard.retoDeRacha') }}</h4>
                <div class="rounded-xl border border-white/10 bg-gray-900/40 p-3">
                    <div class="flex items-center justify-between text-sm">
                        <span class="font-semibold">{{ $t('StreakCard.retoDe0Dias', [goal.next]) }}</span>
                        <span class="text-xs text-gray-400">{{ $t('StreakCard.dia0De1', [s.streak, goal.next]) }}</span>
                    </div>
                    <div class="mt-2 h-2.5 rounded-full bg-gray-700 overflow-hidden" role="progressbar"
                        :aria-valuenow="s.streak" aria-valuemin="0" :aria-valuemax="goal.next"
                        :aria-label="$t('StreakCard.retoDe0Dias', [goal.next])">
                        <div class="h-full rounded-full transition-[width] duration-700"
                            :style="{ width: `${Math.max(goal.pct, s.streak ? 4 : 0)}%`, background: barColor }"></div>
                    </div>
                    <div class="mt-1 flex justify-between text-[10px] text-gray-500">
                        <span>0</span>
                        <span v-if="goalReward" class="flex items-center gap-1 text-barro font-semibold">
                            <TominIcon :size="12" />{{ $t('StreakCard.n0AlCumplirlo', [goalReward]) }}
                        </span>
                        <span v-else>{{ goal.next }}</span>
                    </div>
                </div>
            </div>
        </div>
    </section>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted } from 'vue'
import { onAccountRefresh } from '../../data/account/freshness.js'
import StreakFlame from './StreakFlame.vue'
import StreakWeek from './StreakWeek.vue'
import ChimalliIcon from '../tianquiz/ChimalliIcon.vue'
import TominIcon from '../tianquiz/TominIcon.vue'
import { streakSnapshot, streakTier, streakGoal, streakStart, loadStudyDays, frozenDays, parseDay, WEEK_NAMES } from '../../data/learning/streak.js'
import { tianquiz, loadTianquiz } from '../../data/tianquiz/tianquiz.js'
import { t as tr } from '../../i18n/index.js'
import { dateLocale } from '../../i18n/index.js'

const props = defineProps({
    /** Usuario del store (streak, studiedToday, lastStudyDate) */
    user: { type: Object, default: null },
    /** Mejor racha guardada (por idioma); se muestra la mayor entre esa y la actual */
    bestStreak: { type: Number, default: 0 },
})

const s = computed(() => streakSnapshot(props.user))

// Días estudiados de la semana (fuego gris en los que ya no son de la racha actual) y chimalli guardados
onMounted(() => {
    loadStudyDays()
    loadTianquiz().catch(() => { /* sin conexión: sin tarjeta del chimalli */ })
})
const shop = computed(() => tianquiz.value)
/** Premio en tomīn del siguiente reto */
const goalReward = computed(() => shop.value?.goals?.[goal.value.next] ?? 0)
const chimalliHint = computed(() => {
    // El último día de esta semana que cuidó un chimalli
    const last = [...(frozenDays.value || [])].sort().pop()
    const weekAgo = new Date(); weekAgo.setDate(weekAgo.getDate() - 7)
    const cared = last && parseDay(last) > weekAgo ? tr('js.StreakCard.el0TeCuidoLa', [WEEK_NAMES[parseDay(last).getDay()]]) : ''
    if (shop.value.chimalli >= shop.value.chimalliMax) return cared || tr('js.StreakCard.cuidanTuRachaUnDia')
    return cared + tr('js.StreakCard.elLunesRecibesOtro')
})
const offRefresh = onAccountRefresh(() => loadStudyDays(true))
onBeforeUnmount(offRefresh)
const lit = computed(() => s.value.streak > 0 && s.value.today)
const tier = computed(() => streakTier(s.value.streak))
const goal = computed(() => streakGoal(s.value.streak))
const best = computed(() => Math.max(props.bestStreak || 0, s.value.streak))

const hint = computed(() => {
    if (lit.value) return tr('js.StreakCard.hoyYaEstudiasteVuelveManana')
    if (s.value.streak > 0) return tr('js.StreakCard.hazUnaLeccionHoyPara')
    if (s.value.lastStudyDate) return tr('js.StreakCard.tuRachaSeApagoUna')
    return tr('js.StreakCard.hazTuPrimeraLeccionPara')
})

const startedText = computed(() => {
    const d = streakStart(s.value, frozenDays.value)
    return d ? d.toLocaleDateString(dateLocale(), { day: 'numeric', month: 'short', year: 'numeric' }) : '—'
})

const heroStyle = computed(() => {
    const c = lit.value ? tier.value.outer : '#6B7280'
    return { background: `radial-gradient(120% 90% at 50% 0%, ${c}40 0%, ${c}14 45%, transparent 75%)` }
})
const barColor = computed(() => lit.value
    ? `linear-gradient(90deg, ${tier.value.outer}, ${tier.value.inner})`
    : '#6B7280')
</script>

<style scoped>
.streak-card-flicker > :deep(svg) {
    transform-origin: 50% 90%;
    animation: card-flicker 2.4s ease-in-out infinite;
}
@keyframes card-flicker {
    0%, 100% { transform: scale(1, 1) rotate(0deg); }
    30% { transform: scale(1.03, 0.97) rotate(-1.5deg); }
    60% { transform: scale(0.98, 1.04) rotate(1deg); }
}
@media (prefers-reduced-motion: reduce) {
    .streak-card-flicker > :deep(svg) { animation: none; }
}
</style>
