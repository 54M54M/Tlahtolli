<template>
    <!-- «Un consejo» (src/data/learning/tip.js): correcta frente a la elegida y mini ejercicio de 2 opciones -->
    <div class="md:px-10 md:py-3">
        <div class="rounded-xl border border-white/10 bg-gray-900/40 px-4 py-3 space-y-2 text-[15px] md:text-base leading-snug">
            <p class="text-gray-300 text-sm">{{ tip.intro }}</p>
            <div class="border-t border-line pt-2 space-y-2">
                <div>
                    <p>
                        <span class="font-semibold border-b-2 border-dotted border-white/40">
                            <template v-if="tip.diff.where === 'end'">{{ tip.diff.same }}<span class="text-turquesa">{{ tip.diff.a }}</span></template>
                            <template v-else-if="tip.diff.where === 'start'"><span class="text-turquesa">{{ tip.diff.a }}</span>{{ tip.diff.same }}</template>
                            <template v-else><span class="text-turquesa">{{ tip.correct.text }}</span></template>
                        </span>
                        <span v-if="tip.correct.meaning" class="text-gray-400"> = {{ tip.correct.meaning }}</span>
                    </p>
                    <p v-if="tip.correct.note" class="text-[11px] md:text-xs text-gray-500 mt-0.5">{{ tip.correct.note }}</p>
                </div>
                <div>
                    <p>
                        <span class="font-semibold border-b-2 border-dotted border-white/40">
                            <template v-if="tip.diff.where === 'end'">{{ tip.diff.same }}<span class="text-error">{{ tip.diff.b }}</span></template>
                            <template v-else-if="tip.diff.where === 'start'"><span class="text-error">{{ tip.diff.b }}</span>{{ tip.diff.same }}</template>
                            <template v-else><span class="text-error">{{ tip.chosen.text }}</span></template>
                        </span>
                        <span v-if="tip.chosen.meaning" class="text-gray-400"> = {{ tip.chosen.meaning }}</span>
                    </p>
                    <p class="text-[11px] md:text-xs text-error/80 mt-0.5">{{ $t('TipStep.laQueElegiste') }}</p>
                </div>
            </div>
        </div>

        <p class="mt-4 mb-1 text-gray-400 text-xs uppercase tracking-wider font-semibold">{{ $t('TipStep.completa') }}</p>
        <p class="text-lg md:text-xl font-semibold mb-3 break-words">
            <span v-if="tip.prompt" class="border-b-2 border-dotted border-white/40">{{ tip.prompt }}</span>
            <span v-if="tip.prompt"> → </span>
            <span v-if="answered" :class="ok ? 'text-turquesa' : 'text-error'">{{ tip.correct.text }}</span>
            <span v-else class="inline-block w-24 border-b-2 border-white/70 align-baseline"></span>
        </p>

        <div class="grid grid-cols-2 gap-3">
            <button v-for="(opt, i) in tip.options" :key="i" type="button" :disabled="answered" @click="selected = i"
                class="tl-choice min-h-[52px] p-2 flex items-center justify-center text-center break-words text-sm md:text-base"
                :class="state(i)">{{ opt }}</button>
        </div>

        <!-- Espacio para el botón fijo (móvil); en escritorio el botón va debajo -->
        <div class="h-24 md:hidden"></div>
        <div class="tl-kb fixed bottom-0 left-0 right-0 p-5 max-w-2xl mx-auto md:max-w-none md:z-40 md:p-4 md:pointer-events-none"   :class="{ hidden: answered }">
            <div class="md:max-w-2xl md:mx-auto md:p-[4px] md:flex md:justify-end">  <!-- mismo lugar y ancho que «Entendido» (FeedbackModal) -->
                <button type="button" :disabled="selected === null" @click="check"
                    class="w-full md:w-48 md:pointer-events-auto bg-turquesa-deep hover:bg-turquesa-deeper text-white py-5 md:py-3 px-8 rounded-lg disabled:bg-line disabled:text-stone-500 text-lg font-medium">
                    {{ $t('TipStep.verificar') }}
                </button>
            </div>
        </div>

        <FeedbackModal :show="answered" :title="ok ? $t('TipStep.esoEs') : $t('TipStep.eraLaOtra')"
            :message="ok ? $t('TipStep.ahoraVuelveAIntentarEl') : $t('TipStep.laCorrectaEs0Ahora', [tip.correct.text])"
            :is-correct="ok" @continue="$emit('done', ok)" />
    </div>
</template>

<script setup>
import { computed, ref } from 'vue'
import FeedbackModal from './FeedbackModal.vue'

const props = defineProps({
    /** buildTip() de src/data/learning/tip.js */
    tip: { type: Object, required: true },
})
defineEmits(['done'])

const selected = ref(null)
const answered = ref(false)
const ok = computed(() => selected.value === props.tip.correctIndex)

function check() {
    if (selected.value === null || answered.value) return
    answered.value = true
}

function state(i) {
    if (answered.value && i === props.tip.correctIndex) return 'is-correct'
    if (answered.value && i === selected.value) return 'is-wrong'
    if (answered.value) return 'opacity-60'
    return selected.value === i ? 'is-selected' : ''
}
</script>
