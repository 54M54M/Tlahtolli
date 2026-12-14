<template>
    <!-- Detalle de una letra del glosario (alfabeto o silabario): sonido, pista, sílabas con su sonido y ejemplo -->
    <Teleport to="body">
        <div v-if="letter" class="fixed inset-0 z-[60] bg-black/60 flex items-end md:items-center justify-center" @click.self="$emit('close')">
            <div class="bg-surface-1 text-white w-full md:max-w-sm rounded-t-2xl md:rounded-2xl p-5 pb-[max(1.25rem,env(safe-area-inset-bottom))]"
                role="dialog" aria-modal="true" :aria-label="$t('LetterSheet.letra0', [letter.letter])">
                <div class="flex items-start gap-4">
                    <span class="min-w-[4rem] h-16 px-3 rounded-xl bg-slate-800 border border-slate-600 flex items-center justify-center text-3xl font-extrabold">{{ letter.letter }}</span>
                    <div class="flex-1 min-w-0">
                        <p v-if="sound" class="text-lg">{{ $t('LetterSheet.suena') }} <b class="text-cyan-400">«{{ sound }}»</b></p>
                        <p v-else class="text-lg">{{ $t('LetterSheet.suenaComoSeEscribe') }}</p>
                        <p v-if="letter.hint" class="text-sm text-gray-300 mt-1">{{ letter.hint }}</p>
                    </div>
                    <button type="button" class="text-gray-400 hover:text-white text-xl leading-none px-1" :aria-label="$t('LetterSheet.cerrar')" @click="$emit('close')">✕</button>
                </div>

                <div v-if="syllables.length" class="mt-4 grid grid-cols-5 gap-2">
                    <div v-for="s in syllables" :key="s.written" class="rounded-lg border py-2 text-center"
                        :class="s.written === focus ? 'bg-cyan-500/15 border-cyan-400' : 'bg-slate-800 border-slate-600'">
                        <span class="block font-bold">{{ s.written }}</span>
                        <span v-if="s.sound" class="block text-xs text-cyan-400">{{ s.sound }}</span>
                    </div>
                </div>

                <p v-if="letter.example" class="mt-4 text-sm text-gray-300">{{ $t('LetterSheet.ejemplo') }} <b class="text-white">{{ letter.example }}</b></p>
            </div>
        </div>
    </Teleport>
</template>

<script setup>
import { computed } from 'vue'
import { letterSound, syllableSounds } from '../../data/glossary/letterSound.js'

const props = defineProps({
    letter: { type: Object, default: null },
    // Sílaba tocada en el silabario (se resalta)
    focus: { type: String, default: '' },
})
defineEmits(['close'])

const sound = computed(() => letterSound(props.letter))
const syllables = computed(() => syllableSounds(props.letter))
</script>
