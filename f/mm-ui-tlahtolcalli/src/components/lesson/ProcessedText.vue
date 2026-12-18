<template>
    <!-- Los espacios entre palabras son segmentos normales (" "): ahí el texto puede saltar de línea dentro de
         la burbuja. Antes además se agregaba un &nbsp; por palabra: doble espacio y saltos raros. -->
    <span class="processed-text" @click="showHint && markWordHintSeen()">
        <template v-for="(segment, index) in processedSegments" :key="index">
            <template v-if="segment.isWord && segment.hasPronunciation && exerciseType !== 'fill-blank'">
                <!-- DEBUG: Agrega un estilo temporal para ver quÃ© palabras tienen tooltip -->
                <!-- <span style="background-color: yellow; color: black">[TOOLTIP]</span> -->
                <PronunciationTooltip :word="segment.text" :pronunciation="segment.pronunciation"
                    :translation="segment.translation" :example="segment.example" :breakdown="segment.breakdown" :language="language"
                    :show-result="showResult" :is-correct="isCorrect">
                    {{ segment.text }}
                </PronunciationTooltip>
            </template>
            <template v-else>
                <!-- DEBUG: Palabras sin tooltip -->
                <!-- <span style="background-color: lightgray">[NO-TOOLTIP]</span> -->
                <span :class="{
                    'border-b-2 border-dotted border-gray-400': segment.isWord && exerciseType !== 'fill-blank'
                }">
                    {{ segment.text }}
                </span>
            </template>
        </template>
    </span>

    <!-- <span class="processed-text">
        <template v-for="(segment, index) in processedSegments" :key="index">
            <template v-if="segment.isWord && segment.hasPronunciation && exerciseType !== 'fill-blank'">
                <PronunciationTooltip :word="segment.text" :pronunciation="segment.pronunciation"
                    :translation="segment.translation" :example="segment.example" :breakdown="segment.breakdown" :language="language"
                    :show-result="showResult" :is-correct="isCorrect">
                    {{ segment.text }}
                </PronunciationTooltip>
            </template>
            <template v-else>
                <span :class="{
                    'border-b-2 border-dotted border-gray-400': segment.isWord && exerciseType !== 'fill-blank'
                }">
                    {{ segment.text }}
                </span>
            </template>
            <span v-if="segment.spaceAfter">&nbsp;</span>
        </template>
    </span> -->

</template>

<script>
import PronunciationTooltip from './PronunciationTooltip.vue';
import { segmentPrompt } from '../../data/learning/promptHints.js';
import { wordHintSeen, markWordHintSeen } from '../../data/learning/wordHint.js';

export default {
    name: 'ProcessedText',
    components: {
        PronunciationTooltip
    },
    props: {
        text: {
            type: String,
            required: true
        },
        language: {
            type: String,
            required: true
        },
        vocabulary: {
            type: [Array, Object], // Acepta tanto array como objeto
            default: () => []
        },
        showResult: {
            type: Boolean,
            default: false
        },
        isCorrect: {
            type: Boolean,
            default: false
        },
        exerciseType: {
            type: String,
            default: 'multiple-choice' // Valor por defecto
        },
        // Mostrar el mensaje de ayuda «Toca las palabras subrayadas…» (solo antes de responder)
        hint: {
            type: Boolean,
            default: false
        },
        // Aclaración de la burbuja («forma común», «otra forma»): elige cuál de las formas es la pista
        note: {
            type: String,
            default: ''
        },
        // Respuesta del ejercicio en el idioma: la pista muestra esa forma y no otra con el mismo significado
        answer: {
            type: String,
            default: ''
        }
    },
    data() {
        return {
            processedSegments: []
        };
    },
    watch: {
        // Avisa a la vista si debe mostrar el mensaje de ayuda (WordHint) bajo la burbuja
        showHint: {
            immediate: true,
            handler(v) { this.$emit('hint', v); }
        },
        text: {
            immediate: true,
            handler(newText) {
                this.processText(newText);
            }
        },
        language: {
            handler() {
                this.processText(this.text);
            }
        },
        vocabulary: {
            handler() {
                this.processText(this.text);
            },
            deep: true
        },
        note() {
            this.processText(this.text);
        },
        answer() {
            this.processText(this.text);
        }
    },
    emits: ['hint'],
    computed: {
        /** El mensaje de ayuda solo cuando hay palabras con pista y aún no se ha tocado ninguna. */
        showHint() {
            return this.hint && !wordHintSeen.value && this.exerciseType !== 'fill-blank'
                && this.processedSegments.some(s => s.isWord && s.hasPronunciation);
        }
    },
    methods: {
        markWordHintSeen,
        processText(text) {
            // Frase completa (eligiendo la forma de la nota) o palabra por palabra, solo coincidencias exactas
            this.processedSegments = segmentPrompt(text, this.vocabulary, this.note, this.answer).map((seg) => ({
                text: seg.text,
                isWord: seg.isWord,
                hasPronunciation: !!seg.item,
                pronunciation: seg.item?.pronunciation || '',
                translation: seg.item?.translation || '',
                example: seg.item?.example || '',
                breakdown: seg.item?.breakdown || '',
            }));
        }
    }
}
</script>

<style scoped>
.processed-text {
    word-wrap: break-word;
    line-height: 1.5;
}
</style>