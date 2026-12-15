<template>
    <!-- Final de la lección, después de EXP, aciertos y tiempo: el fuego se enciende y cuenta la racha.
         Si hoy ya se había estudiado, el fuego ya está encendido (sin animación de encendido). -->
    <div class="text-center flex flex-col items-center" role="status" aria-live="polite">
        <div class="relative w-40 h-40 flex items-center justify-center mt-2" aria-hidden="true">
            <!-- Brillo detrás -->
            <span class="absolute inset-4 rounded-full blur-2xl transition-opacity duration-700"
                :style="{ background: tier.outer, opacity: on ? 0.35 : 0 }"></span>
            <!-- Onda al encender -->
            <span v-if="on && lit" class="streak-ring absolute inset-6 rounded-full border-4" :style="{ borderColor: tier.inner }"></span>
            <!-- Chispas -->
            <template v-if="on && lit">
                <span v-for="i in 7" :key="i" class="streak-spark absolute bottom-10 w-1.5 h-1.5 rounded-full"
                    :style="sparkStyle(i)"></span>
            </template>

            <!-- Apagado (antes) y encendido (después) -->
            <span class="absolute transition-opacity duration-300" :class="on ? 'opacity-0' : 'opacity-100'">
                <StreakFlame :days="after.streak" muted :size="112" />
            </span>
            <span v-if="on" :class="lit ? 'streak-ignite' : ''" class="absolute">
                <span class="streak-flicker block">
                    <StreakFlame :days="after.streak" :size="112" />
                </span>
            </span>
        </div>

        <div class="h-16 relative w-full flex items-end justify-center">
            <p :key="shown" class="text-6xl font-extrabold font-display leading-none"
                :class="counted ? [tier.text, lit ? 'streak-count-in' : ''] : 'text-gray-400'">{{ shown }}</p>
        </div>
        <p class="text-lg font-bold" :class="counted ? tier.text : 'text-gray-400'">
            {{ shown === 1 ? $t('StreakCelebration.diaDeRacha') : $t('StreakCelebration.diasDeRacha') }}
        </p>
        <p class="mt-2 text-gray-300 text-sm max-w-xs min-h-[2.5em]">{{ counted ? message : '' }}</p>

        <div class="w-full max-w-sm mt-4 rounded-xl border border-white/10 bg-gray-900/40 p-3">
            <StreakWeek :s="counted ? after : before" :ignite="lit && counted" />
        </div>
        <p v-if="offline" class="mt-3 text-xs text-amber-200">
            {{ $t('StreakCelebration.sinConexionTuRachaSe') }}
        </p>

        <!-- Botón con frase al azar -->
        <div class="w-full flex flex-col fixed bottom-0 left-0 right-0 p-4 bg-surface-0 md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0 md:border-t md:border-gray-700">
            <div class="w-full flex flex-col gap-3 md:flex-row md:max-w-2xl md:mx-auto md:p-[4px]">
                <button type="button" @click="$emit('continue')" data-tl-sound="tap"
                    class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg transition-colors w-full uppercase">
                    {{ buttonText }}
                </button>
            </div>
        </div>
        <div class="h-20 md:hidden"></div>
    </div>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import StreakFlame from './StreakFlame.vue'
import StreakWeek from './StreakWeek.vue'
import { streakTier, streakMessage, streakButtonText, loadStudyDays } from '../../data/learning/streak.js'
import { feedback } from '../../data/app/feedback.js'
import { reduceMotion } from '../../data/account/uiPrefs.js'

const props = defineProps({
    /** lastStreak de src/data/learning/streak.js: { before, after, lit, offline } */
    result: { type: Object, required: true },
})
defineEmits(['continue'])

const before = computed(() => props.result.before)
const after = computed(() => props.result.after)
const lit = computed(() => props.result.lit)
const offline = computed(() => props.result.offline)
const tier = computed(() => streakTier(after.value.streak))

// Fases: apagado → se enciende → cambia el número
const on = ref(!lit.value)
const counted = ref(!lit.value)
const shown = computed(() => (counted.value ? after.value.streak : before.value.streak))

const message = streakMessage(props.result)
const buttonText = streakButtonText(props.result)

const timers = []
onMounted(() => {
    loadStudyDays()
    if (!lit.value) return
    const reduce = reduceMotion()   // sistema o Preferencias → Animaciones apagadas
    if (reduce) { on.value = true; counted.value = true; feedback('fire'); return }
    // Se enciende con sonido de fuego (y vibración, según las preferencias: src/data/app/feedback.js)
    timers.push(setTimeout(() => { on.value = true; feedback('fire') }, 450))
    timers.push(setTimeout(() => { counted.value = true }, 1000))
})
onBeforeUnmount(() => timers.forEach(clearTimeout))

function sparkStyle(i) {
    const x = (i - 4) * 14
    return {
        left: `calc(50% + ${x}px)`,
        background: i % 2 ? tier.value.inner : tier.value.outer,
        animationDelay: `${(i % 3) * 0.12}s`,
        '--dx': `${(i - 4) * 6}px`,
    }
}
</script>

<style scoped>
.streak-ignite {
    animation: ignite 0.7s cubic-bezier(0.34, 1.56, 0.64, 1) both;
}
@keyframes ignite {
    0% { transform: scale(0.2) translateY(20px); opacity: 0; filter: brightness(2); }
    60% { transform: scale(1.15) translateY(-4px); opacity: 1; }
    100% { transform: scale(1) translateY(0); filter: brightness(1); }
}
.streak-flicker {
    transform-origin: 50% 90%;
    animation: flicker 2.2s ease-in-out 0.7s infinite;
}
@keyframes flicker {
    0%, 100% { transform: scale(1, 1) rotate(0deg); }
    25% { transform: scale(1.04, 0.96) rotate(-2deg); }
    50% { transform: scale(0.97, 1.05) rotate(1.5deg); }
    75% { transform: scale(1.02, 0.99) rotate(-1deg); }
}
.streak-ring {
    animation: ring 0.9s ease-out both;
}
@keyframes ring {
    from { transform: scale(0.4); opacity: 0.9; }
    to { transform: scale(1.6); opacity: 0; }
}
.streak-spark {
    animation: spark 1.1s ease-out both;
}
@keyframes spark {
    0% { transform: translate(0, 0) scale(1); opacity: 1; }
    100% { transform: translate(var(--dx), -90px) scale(0.2); opacity: 0; }
}
.streak-count-in {
    animation: count-in 0.45s cubic-bezier(0.34, 1.56, 0.64, 1) both;
}
@keyframes count-in {
    from { transform: translateY(70%) scale(0.6); opacity: 0; }
    to { transform: translateY(0) scale(1); opacity: 1; }
}

@media (prefers-reduced-motion: reduce) {
    .streak-ignite, .streak-flicker, .streak-ring, .streak-spark { animation: none; }
    .streak-count-in { animation: none; }
}
</style>
