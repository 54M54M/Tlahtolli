<template>
    <!-- Semana de la racha (domingo a sábado). Con fuego y número los días de la racha actual;
         fuego gris los días estudiados de una racha que ya se apagó y hoy si aún no se estudia. -->
    <ol class="grid grid-cols-7 gap-1.5" :aria-label="$t('StreakWeek.rachaDeEstaSemana')">
        <li v-for="d in days" :key="d.iso" class="flex flex-col items-center gap-1"
            :aria-label="`${d.name}: ${ariaState(d)}`">
            <span class="text-[11px] font-bold"
                :class="d.state === 'done' ? tier.text : d.state === 'frozen' ? 'text-azul-maya' : d.isToday ? 'text-gray-200' : 'text-gray-500'">{{ d.label }}</span>
            <span class="relative w-full aspect-[4/5] rounded-xl flex items-center justify-center"
                :class="cellClass(d)">
                <!-- Lo cuidó un chimalli: escudo sin número (mantiene la racha, pero no suma) -->
                <span v-if="d.state === 'frozen'" class="relative flex">
                    <ChimalliIcon size="1.75em" />
                </span>
                <template v-else-if="d.state === 'done' || d.state === 'pending' || d.state === 'off'">
                    <span :class="{ 'streak-week-ignite': ignite && d.isToday && d.state === 'done' }" class="relative flex">
                        <StreakFlame :days="d.state === 'done' ? s.streak : 0" :muted="d.state !== 'done'" size="1.75em" />
                        <span v-if="d.n" class="absolute inset-x-0 bottom-[2px] text-center text-[10px] font-extrabold text-white drop-shadow">
                            {{ d.n > 99 ? '99+' : d.n }}
                        </span>
                    </span>
                </template>
            </span>
        </li>
    </ol>
</template>

<script setup>
import { computed } from 'vue'
import StreakFlame from './StreakFlame.vue'
import ChimalliIcon from '../tianquiz/ChimalliIcon.vue'
import { streakWeek, streakTier, studyDays, frozenDays } from '../../data/learning/streak.js'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({
    /** { streak, today, lastStudyDate } (streakSnapshot) */
    s: { type: Object, required: true },
    /** Animar el fuego de hoy (final de la lección) */
    ignite: { type: Boolean, default: false },
})

const days = computed(() => streakWeek(props.s, new Date(), studyDays.value, frozenDays.value))
const tier = computed(() => streakTier(props.s.streak))

function cellClass(d) {
    if (d.state === 'done') return 'bg-gray-700/70 border border-white/10'
    if (d.state === 'frozen') return 'bg-azul-maya/15 border border-azul-maya/50'
    if (d.state === 'pending') return 'bg-gray-800 border border-dashed border-gray-500'
    if (d.state === 'off') return 'bg-gray-700/40 border border-white/10'
    if (d.state === 'missed') return 'bg-gray-800/60 border border-white/5'
    return 'bg-gray-800/40 border border-white/5'
}

function ariaState(d) {
    if (d.state === 'done') return tr('js.StreakWeek.dia0DeRacha', [d.n])
    if (d.state === 'frozen') return tr('js.StreakWeek.loCuidoUnChimalli')
    if (d.state === 'pending') return tr('js.StreakWeek.hoyFaltaEstudiar')
    if (d.state === 'off') return 'estudiaste, racha apagada'
    if (d.state === 'missed') return tr('js.StreakWeek.sinEstudiar')
    return tr('js.StreakWeek.proximo')
}
</script>

<style scoped>
.streak-week-ignite {
    animation: week-ignite 0.6s cubic-bezier(0.34, 1.56, 0.64, 1) 1.1s both;
}
@keyframes week-ignite {
    from { transform: scale(0); opacity: 0; }
    to { transform: scale(1); opacity: 1; }
}
@media (prefers-reduced-motion: reduce) {
    .streak-week-ignite { animation: none; }
}
</style>
