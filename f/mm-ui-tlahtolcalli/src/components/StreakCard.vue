<template>
    <!-- Racha en Estadísticas: fuego grande, semana, reto y récord.
         Gris mientras hoy no se haya hecho una lección (la racha sigue, pero falta el día de hoy). -->
    <section class="mb-4 rounded-lg bg-gray-800 shadow-md overflow-hidden" aria-labelledby="streak-card-title">
        <div class="relative px-4 pt-4 pb-5 text-center" :style="heroStyle">
            <h3 id="streak-card-title" class="text-left font-bold">Racha</h3>

            <div class="mt-2 flex justify-center" :class="{ 'streak-card-flicker': lit }">
                <StreakFlame :days="s.streak" :muted="!lit" :size="76" />
            </div>
            <p class="mt-1 text-5xl font-extrabold leading-none font-display" :class="lit ? tier.text : 'text-gray-400'">
                {{ s.streak }}
            </p>
            <p class="mt-1 text-sm font-semibold" :class="lit ? tier.text : 'text-gray-400'">
                {{ s.streak === 1 ? 'día de racha' : 'días de racha' }}
            </p>
            <p class="mt-2 text-xs text-gray-300">{{ hint }}</p>
        </div>

        <div class="px-4 pb-4 space-y-4">
            <div class="rounded-xl border border-white/10 bg-gray-900/40 p-3">
                <StreakWeek :s="s" />
            </div>

            <!-- Reto: la siguiente meta -->
            <div>
                <h4 class="text-sm font-bold mb-2">Reto de racha</h4>
                <div class="rounded-xl border border-white/10 bg-gray-900/40 p-3">
                    <div class="flex items-center justify-between text-sm">
                        <span class="font-semibold">Reto de {{ goal.next }} días</span>
                        <span class="text-xs text-gray-400">Día {{ s.streak }} de {{ goal.next }}</span>
                    </div>
                    <div class="mt-2 h-2.5 rounded-full bg-gray-700 overflow-hidden" role="progressbar"
                        :aria-valuenow="s.streak" aria-valuemin="0" :aria-valuemax="goal.next"
                        :aria-label="`Reto de ${goal.next} días`">
                        <div class="h-full rounded-full transition-[width] duration-700"
                            :style="{ width: `${Math.max(goal.pct, s.streak ? 4 : 0)}%`, background: barColor }"></div>
                    </div>
                    <div class="mt-1 flex justify-between text-[10px] text-gray-500">
                        <span>0</span><span>{{ goal.next }}</span>
                    </div>
                </div>
            </div>

            <div class="grid grid-cols-2 rounded-xl border border-white/10 bg-gray-900/40 divide-x divide-white/10 text-center">
                <div class="p-3">
                    <p class="text-sm font-bold">{{ startedText }}</p>
                    <p class="text-[11px] text-gray-400">Racha iniciada</p>
                </div>
                <div class="p-3">
                    <p class="text-sm font-bold">{{ best }} {{ best === 1 ? 'día' : 'días' }}</p>
                    <p class="text-[11px] text-gray-400">Mejor racha</p>
                </div>
            </div>
        </div>
    </section>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted } from 'vue'
import { onAccountRefresh } from '../data/freshness.js'
import StreakFlame from './StreakFlame.vue'
import StreakWeek from './StreakWeek.vue'
import { streakSnapshot, streakTier, streakGoal, streakStart, loadStudyDays } from '../data/streak.js'

const props = defineProps({
    /** Usuario del store (streak, studiedToday, lastStudyDate) */
    user: { type: Object, default: null },
    /** Mejor racha guardada (por idioma); se muestra la mayor entre esa y la actual */
    bestStreak: { type: Number, default: 0 },
})

const s = computed(() => streakSnapshot(props.user))

// Días estudiados de la semana (fuego gris en los que ya no son de la racha actual)
onMounted(() => loadStudyDays())
const offRefresh = onAccountRefresh(() => loadStudyDays(true))
onBeforeUnmount(offRefresh)
const lit = computed(() => s.value.streak > 0 && s.value.today)
const tier = computed(() => streakTier(s.value.streak))
const goal = computed(() => streakGoal(s.value.streak))
const best = computed(() => Math.max(props.bestStreak || 0, s.value.streak))

const hint = computed(() => {
    if (lit.value) return '¡Hoy ya estudiaste! Vuelve mañana para que siga creciendo.'
    if (s.value.streak > 0) return 'Haz una lección hoy para que no se apague.'
    if (s.value.lastStudyDate) return 'Tu racha se apagó. Una lección y vuelve a encenderse.'
    return 'Haz tu primera lección para encender tu racha.'
})

const startedText = computed(() => {
    const d = streakStart(s.value)
    return d ? d.toLocaleDateString('es-MX', { day: 'numeric', month: 'short', year: 'numeric' }) : '—'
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
