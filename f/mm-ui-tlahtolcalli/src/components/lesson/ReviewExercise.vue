<template>
    <!-- Un ejercicio de repaso (rápido o de errores) con el mismo diseño que LessonView: pregunta afuera en
         escritorio, etiqueta del paso, personaje con burbuja, opciones, Verificar abajo y FeedbackModal.
         Solo dibuja: el estado (seleccionada, resultado) lo lleva la vista que lo usa. -->
    <div class="flex-1 flex justify-center items-center md:mt-[9%] overflow-hidden">
        <div class="flex flex-col w-full items-center">
            <div class="w-full">
                <!-- QUESTION DESKTOP -->
                <div class="hidden md:block ml-20">
                    <p class="text-xs font-bold tracking-widest uppercase mb-1 flex items-center gap-1" :class="badge.cls">
                        <span aria-hidden="true">{{ badge.icon }}</span>{{ badge.label }}
                    </p>
                </div>
                <h1 class="hidden md:block text-3xl ml-20 font-bold mb-4">{{ exercise.question }}</h1>
            </div>

            <div class="w-full max-w-2xl md:max-w-4xl">
                <Card>
                    <!-- QUESTION MOBILE -->
                    <div class="md:hidden">
                        <p class="text-xs font-bold tracking-widest uppercase mb-1 flex items-center gap-1" :class="badge.cls">
                            <span aria-hidden="true">{{ badge.icon }}</span>{{ badge.label }}
                        </p>
                    </div>
                    <h2 class="md:hidden block mb-4 text-xl font-semibold">{{ exercise.question }}</h2>

                    <!-- Selecciona los pares: avanza solo al terminar -->
                    <div v-if="exercise.type === 'match'" class="md:px-10 md:py-3 mt-6 md:mt-0">
                        <MatchPairs :key="`rx-${index}`" :pairs="exercise.pairs" :left="exercise.left" :right="exercise.right"
                            @done="$emit('match-done', $event)" />
                    </div>

                    <div v-else class="md:flex md:gap-2 md:px-10 md:py-3 md:scale-125">
                        <div class="flex ml-2 md:justify-center mb-3 md:mb-0 md:w-1/3">
                            <ExerciseImage :characterName="exercise.character" :imageState="!showResult || isCorrect"
                                :showAnswer="!!exercise.answer" :altText="$t('QuickReviewView.personaje0', [exercise.character])" />

                            <!-- ANSWER MOBILE -->
                            <div v-if="exercise.answer" class="sm:hidden block mx-3 mt-10 flex-1 min-w-0">
                                <div class="relative">
                                    <div class="absolute top-1/2 -translate-y-1/2 -left-3 w-0 h-0
                                        border-t-[15px] border-t-transparent
                                        border-r-[25px] bg-surface-0 border border-line
                                        border-b-[15px] border-b-transparent z-10"></div>
                                    <div class="relative text-white bg-surface-0 border border-line py-3 px-4 text-center rounded-lg shadow-lg z-20 inline-block max-w-full break-words">
                                        <p class="text-lg font-medium">
                                            {{ exercise.answer }}
                                            <span v-if="exercise.note" class="block mt-1 text-xs md:text-[13px] font-normal text-gray-400">{{ exercise.note }}</span>
                                        </p>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="md:w-2/3 md:pr-2">
                            <!-- ANSWER DESKTOP -->
                            <div v-if="exercise.answer" class="hidden md:block w-full mb-2">
                                <div class="relative md:-ml-7">
                                    <div class="absolute top-1/2 -translate-y-1/4 -left-3 w-0 h-0
                                        border-t-[15px] border-t-transparent
                                        border-r-[25px] bg-surface-0 border border-line
                                        border-b-[15px] border-b-transparent z-10"></div>
                                    <div class="relative text-white bg-surface-0 border border-line py-3 px-4 text-center rounded-lg shadow-lg z-20 inline-block max-w-full break-words">
                                        <p class="text-xl font-medium md:-ml-2">
                                            {{ exercise.answer }}
                                            <span v-if="exercise.note" class="block mt-1 text-xs md:text-[13px] font-normal text-gray-400">{{ exercise.note }}</span>
                                        </p>
                                    </div>
                                </div>
                            </div>

                            <!-- Selección múltiple -->
                            <div class="grid grid-cols-2 gap-3 md:-ml-7">
                                <div v-for="(option, i) in exercise.options" :key="i" class="relative">
                                    <button type="button" :disabled="showResult" :class="choiceState(i)" @click="$emit('select', i)"
                                        class="tl-choice md:h-[58px] h-[65px] p-3 tracking-wider flex items-center justify-center text-center break-words w-full">
                                        <span class="text-sm md:text-base">{{ option }}</span>
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Botón de verificación -->
                    <div v-if="exercise.type !== 'match'" class="tl-kb fixed bottom-0 left-0 right-0 p-5 max-w-2xl mx-auto md:max-w-none md:z-40 md:p-4 md:pointer-events-none"  
                        :class="{ 'md:hidden': showFeedback }">
                        <div class="md:max-w-2xl md:mx-auto md:p-[4px] md:flex md:justify-end">  <!-- mismo lugar y ancho que «Entendido» (FeedbackModal) -->
                            <button type="button" :disabled="selected === null" @click="$emit('verify')"
                                class="w-full md:w-48 md:pointer-events-auto bg-turquesa-deep hover:bg-turquesa-deeper text-white py-5 md:py-3 px-8 rounded-lg disabled:bg-line disabled:text-stone-500 text-lg font-medium">
                                {{ $t('QuickReviewView.verificar') }}
                            </button>
                        </div>
                    </div>

                    <FeedbackModal :show="showFeedback" :title="feedbackTitle" :message="feedbackMessage"
                        :is-correct="isCorrect || exercise.type === 'match'" @continue="$emit('continue')" />
                </Card>
            </div>
        </div>
    </div>
</template>

<script setup>
import { computed } from 'vue'
import Card from '../ui/Card.vue'
import FeedbackModal from './FeedbackModal.vue'
import MatchPairs from './MatchPairs.vue'
import ExerciseImage from './ExerciseImage.vue'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({
    exercise: { type: Object, required: true },
    index: { type: Number, default: 0 },
    /** 'review' (↻ Repaso) o 'mistake' (⟲ Error anterior): mismas etiquetas que en LessonView */
    kind: { type: String, default: 'review' },
    selected: { type: Number, default: null },
    showResult: { type: Boolean, default: false },
    isCorrect: { type: Boolean, default: false },
    showFeedback: { type: Boolean, default: false },
    feedbackTitle: { type: String, default: '' },
    feedbackMessage: { type: String, default: '' },
})
defineEmits(['select', 'verify', 'continue', 'match-done'])

const badge = computed(() => props.kind === 'mistake'
    ? { label: tr('js.LessonView.errorAnterior'), icon: '⟲', cls: 'text-amber-400' }
    : { label: tr('js.LessonView.repaso'), icon: '↻', cls: 'text-turquesa' })

function choiceState(i) {
    if (props.showResult && i === props.exercise.correctAnswer) return 'is-correct'
    if (props.showResult && i === props.selected) return 'is-wrong'
    return props.selected === i ? 'is-selected' : ''
}
</script>
