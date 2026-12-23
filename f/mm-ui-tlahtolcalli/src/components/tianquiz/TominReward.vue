<template>
    <!-- Final de la lección, después de la racha: los tomīn caen al costal y el saldo sube.
         Con Animaciones apagadas (Preferencias) se ve directo el resultado. -->
    <div class="text-center flex flex-col items-center" role="status" aria-live="polite">
        <div class="relative w-60 h-64 flex items-end justify-center" aria-hidden="true">
            <span class="absolute left-8 right-8 top-16 bottom-4 rounded-full blur-2xl bg-barro/30"></span>
            <!-- Tomīn cayendo (uno por tomīn, hasta 10) -->
            <span v-for="b in beans" :key="b.i" class="tomin-bean absolute top-0"
                :style="{ left: `${b.x}px`, animationDelay: `${b.delay}ms`, '--rot': `${b.rot}deg` }">
                <TominIcon :size="36" />
            </span>
            <!-- Costal de yute abierto -->
            <svg class="relative" :class="{ 'sack-bump': animate }" :style="{ '--bumps': beans.length, animationDelay: `${firstLanding}ms` }"
                width="200" height="160" viewBox="0 0 120 96">
                <defs>
                    <pattern id="tl-yute" width="4" height="4" patternUnits="userSpaceOnUse">
                        <path d="M0 0h4M0 2h4" stroke="#7a4f28" stroke-width=".35" opacity=".55" />
                        <path d="M1 0v4M3 0v4" stroke="#e1b27a" stroke-width=".3" opacity=".35" />
                    </pattern>
                </defs>
                <ellipse cx="60" cy="91" rx="40" ry="4" fill="#000" opacity=".35" />
                <path :d="SACK" fill="#b07a45" />
                <path :d="SACK" fill="url(#tl-yute)" />
                <path :d="SACK" fill="none" stroke="#6e3f1d" stroke-width="1.4" />
                <path d="M40 36 C36 54 37 72 44 84" stroke="#e1b27a" stroke-width="2" fill="none" opacity=".35" stroke-linecap="round" />
                <ellipse cx="60" cy="28" rx="34" ry="9" fill="#c98a4b" stroke="#6e3f1d" stroke-width="1.4" />
                <ellipse cx="60" cy="28.5" rx="27" ry="6" fill="#2a170a" />
                <path d="M27 34 C45 40 75 40 93 34" stroke="#ecd3a6" stroke-width="2.2" fill="none" stroke-linecap="round" />
                <path d="M86 37 c4 6 2 12 -2 16 M88 37 c6 4 8 10 6 15" stroke="#ecd3a6" stroke-width="2" fill="none" stroke-linecap="round" />
                <circle cx="60" cy="64" r="11" fill="none" stroke="#6e3f1d" stroke-width="1.3" stroke-dasharray="2 1.6" opacity=".8" />
            </svg>
        </div>

        <p class="mt-4 text-6xl font-extrabold font-display leading-none text-barro">+{{ result.earned }}</p>
        <p class="text-lg font-bold text-barro">{{ TOMIN }}</p>
        <p class="mt-2 text-gray-300 text-sm max-w-xs">{{ message }}</p>

        <div class="w-full max-w-sm mt-5 rounded-xl border border-white/10 bg-gray-900/40 p-3 text-sm text-left space-y-1.5">
            <p v-for="it in result.items" :key="it.label" class="flex justify-between text-gray-300">
                <span>{{ itemLabel(it) }}</span><span class="text-barro font-semibold">+{{ it.amount }}</span>
            </p>
            <div class="border-t border-line pt-1.5 flex justify-between items-center">
                <span class="font-semibold">{{ $t('TominReward.enTuCostal') }}</span>
                <span class="flex items-center gap-1 font-bold text-barro"><TominIcon :size="16" />{{ shown }}</span>
            </div>
        </div>

        <div class="w-full flex flex-col fixed bottom-0 left-0 right-0 p-4 bg-surface-0 md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0">
            <div class="w-full flex flex-col gap-3 md:flex-row md:max-w-2xl md:mx-auto md:p-[4px]">
                <button type="button" @click="$emit('continue')" data-tl-sound="tap"
                    class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg transition-colors w-full uppercase">
                    {{ $t('TominReward.continuar') }}
                </button>
            </div>
        </div>
        <div class="h-20 md:hidden"></div>
    </div>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import TominIcon from './TominIcon.vue'
import { TOMIN } from '../../data/tianquiz/tianquiz.js'
import { animationsOn } from '../../data/account/uiPrefs.js'
import { feedback } from '../../data/app/feedback.js'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({
    /** { earned, balance, items: [{ label, amount, kind, value, name }] } (TominResult del servidor) */
    result: { type: Object, required: true },
})
defineEmits(['continue'])

// Texto de cada línea en el idioma de la app; sin kind (respuesta vieja o sin conexión) se muestra label tal cual
const ITEM_KEYS = { leccion: 'leccion', repaso: 'repaso', nivel_rapido: 'nivelRapido', sin_errores: 'sinErrores', reto: 'reto', nivel: 'nivel', logro: 'logro' }
function itemLabel(it) {
    const key = ITEM_KEYS[it.kind]
    if (!key) return it.label
    return tr(`js.TominReward.items.${key}`, { n: it.value, title: it.name ?? '' })
}

const SACK = 'M28 30 C18 58 18 80 34 88 C48 94 72 94 86 88 C102 80 102 58 92 30 Z'
const STEP_MS = 180   // entre un grano y el siguiente
const FALL_MS = 700   // lo que tarda en caer cada uno

const animate = animationsOn.value
const count = Math.min(10, Math.max(1, props.result.earned || 0))
// Posiciones fijas por grano (no cambian al volver a pintar)
const beans = Array.from({ length: animate ? count : 0 }, (_, i) => ({
    i,
    x: 96 + ((i * 37) % 48) - 12,
    rot: ((i * 53) % 90) - 45,
    delay: 300 + i * STEP_MS,
}))
const firstLanding = 300 + FALL_MS

const start = Math.max(0, (props.result.balance ?? 0) - (props.result.earned ?? 0))
const shown = ref(animate ? start : props.result.balance)
let timer = null

onMounted(() => {
    feedback('claim')
    if (!animate) return
    // El saldo sube al ritmo de los granos
    const total = props.result.earned || 0
    const steps = Math.max(1, beans.length)
    let n = 0
    setTimeout(() => {
        timer = setInterval(() => {
            n++
            shown.value = start + Math.round((total * n) / steps)
            if (n >= steps) { clearInterval(timer); timer = null; shown.value = props.result.balance }
        }, STEP_MS)
    }, firstLanding)
})
onBeforeUnmount(() => { if (timer) clearInterval(timer) })

const message = computed(() => {
    const has = (kind) => props.result.items?.some(it => it.kind === kind)
    if (has('reto')) return tr('js.TominReward.cumplisteUnRetoDeRacha')
    if (has('nivel')) return tr('js.TominReward.subisteDeNivelTuCostal')
    if (has('logro')) return tr('js.TominReward.desbloqueasteUnLogroTuCostal')
    return tr('js.TominReward.tuCostalSeVaLlenando')
})
</script>

<style scoped>
.tomin-bean {
    opacity: 0;
    animation: tomin-drop 700ms cubic-bezier(.45, 0, .8, .5) forwards;
}
@keyframes tomin-drop {
    0%   { opacity: 0; transform: translateY(-20px) rotate(var(--rot)); }
    15%  { opacity: 1; }
    85%  { opacity: 1; transform: translateY(150px) rotate(calc(var(--rot) * -1)); }
    100% { opacity: 0; transform: translateY(165px) rotate(calc(var(--rot) * -1)) scale(.6); }
}
.sack-bump {
    transform-origin: 50% 100%;
    animation: sack-bump 180ms ease-out;
    animation-iteration-count: var(--bumps);
}
@keyframes sack-bump {
    0%, 100% { transform: scale(1, 1); }
    40%      { transform: scale(1.04, .95); }
}
</style>
