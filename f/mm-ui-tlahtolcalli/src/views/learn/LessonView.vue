<template>
    <div class="text-white pt-[10%] flex flex-col -mx-2  md:mx-[-50%]" :class="containerClasses">
        <!-- Header con título dinámico - SOLO se muestra durante la lección -->
        <Header v-if="currentQuestion <= currentExercises.length" variant="lesson" :title="currentUnit.title || ''"
            :subtitle="$t('LessonView.nivel0Unidad1', [currentLevel.levelNum ?? currentLevel.id, currentUnit.unitNum ?? currentUnit.id])" :progressCurrent="currentQuestion - 1"
            :progressTotal="currentExercises.length" :backRoute="`/app/nivel/${currentLevel.id}`"
            @exit-lesson="showExitConfirmModal" @energy-click="handleEnergyClick"/>

        <!-- Loading inicial -->
        <div v-if="dataLoading" class="flex items-center justify-center h-64">
            <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-white"></div>
        </div>

        <!-- Contenido -->
        <!-- «Un consejo» es más alto que un ejercicio: arriba, no centrado (centrado se corta y el scroll brinca) -->
        <div v-else class="flex-1 flex justify-center md:mt-[9%] overflow-hidden"
            :class="currentExercise.type === 'tip' ? 'items-start' : 'items-center'">

            <!-- contenedor flex columna -->
            <div class="flex flex-col w-full items-center">
                <div class="w-full">
                    <!-- QUESTION DESKTOP -->
                    <div class="hidden md:block ml-20">
                        <!-- Etiqueta del paso (src/data/learning/lessonPlan.js): palabra nueva, repaso o error anterior -->
                        <p v-if="badgeInfo" class="text-xs font-bold tracking-widest uppercase mb-1 flex items-center gap-1"
                            :class="badgeInfo.cls">
                            <span aria-hidden="true">{{ badgeInfo.icon }}</span>{{ badgeInfo.label }}
                        </p>
                    </div>
                    <h1 class="hidden md:block text-3xl ml-20 font-bold mb-4">{{ currentExercise.question }}</h1>
                </div>

                <div class="w-full max-w-2xl md:max-w-4xl">
                    <!-- Mostrar ejercicio actual -->
                    <Card v-if="currentQuestion <= currentExercises.length">

                        <!-- QUESTION MOBILE -->
                        <div class="md:hidden">
                        <!-- Etiqueta del paso (src/data/learning/lessonPlan.js): palabra nueva, repaso o error anterior -->
                        <p v-if="badgeInfo" class="text-xs font-bold tracking-widest uppercase mb-1 flex items-center gap-1"
                            :class="badgeInfo.cls">
                            <span aria-hidden="true">{{ badgeInfo.icon }}</span>{{ badgeInfo.label }}
                        </p>
                        </div>
                        <h2 class="md:hidden block mb-4" :class="currentExercise.type === 'tip' ? 'text-3xl font-extrabold font-display' : 'text-xl font-semibold'">{{ currentExercise.question }}</h2>

                        <!-- «Un consejo» de la ronda de corrección (keepGoing): tiene su propio Verificar -->
                        <TipStep v-if="currentExercise.type === 'tip'" :key="`tip-${currentQuestion}`"
                            :tip="currentExercise.tip" @done="onTipDone" />

                        <!-- Tipo: Selecciona los pares (sin personaje ni Verificar: avanza solo al terminar) -->
                        <div v-else-if="currentExercise.type === 'match'" class="md:px-10 md:py-3 mt-6 md:mt-0">
                            <MatchPairs :key="`mp-${currentQuestion}`" :pairs="currentExercise.pairs"
                                :left="currentExercise.left" :right="currentExercise.right" @done="onMatchDone" @miss="onMatchMiss" />
                        </div>

                        <div v-else class="md:flex md:gap-2 md:px-10 md:py-3 md:scale-125">
                            <!-- Imagen placeholder -->
                            <div class="flex ml-2 md:justify-center mb-3 md:mb-0 md:w-1/3">

                                <ExerciseImage :characterName="currentExercise.character"
                                    :imageState="!showResult || isAnswerCorrect" :showAnswer="!!currentExercise.answer"
                                    :altText="$t('LessonView.personaje0', [currentExercise.character])" />

                                <!-- ANSWER MOBILE -->
                                <div v-if="currentExercise.answer" class="sm:hidden block mx-3 mt-10 flex-1 min-w-0">
                                    <div class="relative">
                                        <!-- Pico -->
                                        <div class="absolute top-1/2 -translate-y-1/2 -left-3 w-0 h-0 
                                            border-t-[15px] border-t-transparent
                                            border-r-[25px] bg-surface-0 border border-line
                                            border-b-[15px] border-b-transparent z-10"></div>
                                        <!-- Div principal -->
                                        <div
                                            class="relative text-white bg-surface-0 border border-line py-3 px-4 text-center rounded-lg shadow-lg z-20 inline-block max-w-full break-words">
                                            <p class="text-lg font-medium">
                                                <ProcessedText :text="bubble.text"
                                                    :language="authStore.selectedLanguage"
                                                    :vocabulary="currentUnitVocabulary"
                                                    :exercise-type="currentExercise.type" :note="bubble.note" :answer="bubbleAnswer" :hint="firstLessonOfCourse && !showResult" @hint="wordHintVisible = $event" />
                                                <span v-if="bubble.note" class="block mt-1 text-xs md:text-[13px] font-normal text-gray-400">{{ bubble.note }}</span>
                                            </p>
                                        </div>
                                    </div>
                                    <WordHint :show="wordHintVisible" />
                                </div>

                            </div>

                            <!-- Contenido derecho en desktop -->
                            <div class="md:w-2/3 md:pr-2">

                                <!-- ANSWER DESKTOP -->
                                <div v-if="currentExercise.answer" class="hidden md:block w-full mb-2">
                                    <div class="relative md:-ml-7">
                                        <!-- Pico -->
                                        <div class="absolute top-1/2 -translate-y-1/4 -left-3 w-0 h-0 
                                            border-t-[15px] border-t-transparent
                                            border-r-[25px] bg-surface-0 border border-line
                                            border-b-[15px] border-b-transparent z-10"></div>
                                        <!-- Div principal -->
                                        <div
                                            class="relative text-white bg-surface-0 border border-line py-3 px-4 text-center rounded-lg shadow-lg z-20 inline-block max-w-full break-words">
                                            <p class="text-xl font-medium md:-ml-2">
                                                <ProcessedText :text="bubble.text"
                                                    :language="authStore.selectedLanguage"
                                                    :vocabulary="currentUnitVocabulary"
                                                    :exercise-type="currentExercise.type" :note="bubble.note" :answer="bubbleAnswer" :hint="firstLessonOfCourse && !showResult" @hint="wordHintVisible = $event" />
                                                <span v-if="bubble.note" class="block mt-1 text-xs md:text-[13px] font-normal text-gray-400">{{ bubble.note }}</span>
                                            </p>
                                        </div>
                                    </div>
                                    <WordHint :show="wordHintVisible" />
                                </div>

                                <!-- Tipo: Selección múltiple -->
                                <div v-if="currentExercise.type === 'multiple-choice'"
                                    class="grid grid-cols-2 gap-3 md:-ml-7">
                                    <div v-for="(option, index) in currentExercise.options" :key="index"
                                        class="relative">
                                        <button @click="selectAnswer(index)" :disabled="showResult" :class="choiceState(index)"
                                            class="tl-choice md:h-[58px] h-[65px] p-3 tracking-wider flex items-center justify-center text-center break-words w-full">
                                            <span class="text-sm md:text-base">{{ option }}</span>
                                        </button>
                                    </div>
                                </div>

                                <!-- Tipo: Armar la frase con fichas -->
                                <div v-else-if="currentExercise.type === 'word-bank'" class="md:-ml-7 mt-2">
                                    <WordBank :key="`wb-${currentQuestion}`" v-model="wordBankSel"
                                        :tiles="currentExercise.tiles || []" :disabled="showResult"
                                        :state="showResult ? (isAnswerCorrect ? 'correct' : 'wrong') : null" />
                                </div>

                                <!-- Tipo: Completar espacio -->
                                <div v-else-if="currentExercise.type === 'fill-blank'" class="md:-ml-7">
                                    <textarea v-model="textAnswer" spellcheck="false" autocorrect="off" autocapitalize="off" autocomplete="off" translate="no"
                                        :placeholder="currentExercise.translation || currentExercise.placeholder || $t('LessonView.escribeTuRespuesta')"
                                        :readonly="showResult" :class="{
                                            'border-green-500 bg-green-900/20': showResult && isAnswerCorrect,
                                            'border-error bg-error-soft/20': showResult && !isAnswerCorrect,
                                            'border-gray-600': !showResult,
                                            'cursor-not-allowed': showResult,
                                            'cursor-text': !showResult
                                        }"
                                        class="w-full h-40 md:h-32 outline-none p-3 rounded-lg bg-gray-700 border-2 transition-colors lowercase resize-none"></textarea>
                                    <!-- «No puedo escribir ahora»: salta este y los de escribir por 15 min (src/data/learning/typingPause.js).
                                         Va debajo del cuadro (no en la barra fija de Verificar) para que con el teclado abierto no se encime. -->
                                    <button v-if="!showResult" type="button" @click="skipTyping"
                                        class="tl-flat w-full mt-3 py-2 text-sm font-bold uppercase tracking-wide text-gray-400 hover:text-white bg-transparent">
                                        {{ $t('LessonView.noPuedoEscribirAhora') }}
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Botón de verificación -->
                        <div v-if="currentExercise.type !== 'match' && currentExercise.type !== 'tip'" class="tl-kb fixed bottom-0 left-0 right-0 p-5 max-w-2xl mx-auto md:max-w-none md:z-40 md:p-4 md:pointer-events-none"  
                            :class="{ 'md:hidden': showFeedbackModal }">
                            <div class="md:max-w-2xl md:mx-auto md:p-[4px] md:flex md:justify-end">  <!-- mismo lugar y ancho que «Entendido» (FeedbackModal) -->
                                <button @click="verifyAnswer" :disabled="isVerifying || (currentExercise.type === 'multiple-choice' && selectedAnswer === null) ||
                                    (currentExercise.type === 'fill-blank' && !textAnswer) ||
                                    (currentExercise.type === 'word-bank' && !wordBankSel.length)"
                                    class="w-full md:w-48 md:pointer-events-auto bg-turquesa-deep hover:bg-turquesa-deeper text-white py-5 md:py-3 px-8 rounded-lg disabled:bg-line disabled:text-stone-500 text-lg font-medium">
                                    {{ showResult ? $t('LessonView.continuar') : $t('LessonView.verificar') }}
                                </button>
                            </div>
                        </div>

                        <FeedbackModal :show="showFeedbackModal" :title="feedbackTitle" :message="feedbackMessage"
                            :is-correct="isAnswerCorrect || currentExercise.type === 'match'" :report-context="reportContext" @continue="continueFromModal" />
                    </Card>
                </div>
            </div>
        </div>

      <!-- Mensaje de finalización -->
      <CompletionMessage v-if="!dataLoading && currentQuestion > currentExercises.length" :title="$t('LessonView.leccionCompletada')"
             :back-route="`/app/nivel/${currentLevel.id}`"
             :performance="gradedCount > 0 ? correctAnswersCount / gradedCount : 1"
             :lesson-time="lessonTime" :earned-exp="earnedExp" :pending-sync="pendingSync" class="md:mt-[-10%]"/>

        <!-- MODALES COMPONENTES -->
        <!-- keepGoing: ánimo (2 errores seguidos) o ronda de corrección sin gastar energía (3 o más) -->
        <KeepGoing :mode="keepGoing" @continue="onKeepGoing" />
        <WarningModal :show="showWarningModal" @close="closeWarningModal" @confirm="endSession" />
        <ExitConfirmModal :show="showExitConfirmModalFlag" @close="closeExitConfirmModal"
            @confirm="confirmExitLesson" />
        <SkipTypingSheet :show="showSkipSheet" :minutes="typingPauseMin" @undo="showSkipSheet = false" @confirm="confirmSkipTyping" />

        <NoEnergyModal :show="showNoEnergyModal" :modal-type="noEnergyModalType"
            :current-energy="energyStore.currentEnergy" :max-energy="energyStore.maxEnergy" :required-energy="10"
            :recovery-time="energyStore.getRecoveryTime(requiredEnergyForLesson)"
            :redirect-to="`/app/nivel/${currentLevel.id}`" @return="handleEnergyModalReturn"
            @practice="handlePracticeForEnergy" @close="closeNoEnergyModal" />
    </div>
</template>

<script>
import Card from '../../components/ui/Card.vue';
import Header from '../../components/layout/vHeader.vue';
import { motivationOn } from '../../data/account/uiPrefs.js';
import FeedbackModal from '../../components/lesson/FeedbackModal.vue';
import { exerciseReport } from '../../data/app/report.js';
import WarningModal from '../../components/ui/WarningModal.vue';
import ExitConfirmModal from '../../components/lesson/ExitConfirmModal.vue';
import NoEnergyModal from '../../components/lesson/NoEnergyModal.vue';
import SkipTypingSheet from '../../components/lesson/SkipTypingSheet.vue';
import ProcessedText from '../../components/lesson/ProcessedText.vue';
import WordHint from '../../components/lesson/WordHint.vue';
import { resetWordHint } from '../../data/learning/wordHint.js';
import PronunciationTooltip from '../../components/lesson/PronunciationTooltip.vue';
import ExerciseImage from '../../components/lesson/ExerciseImage.vue';
import CompletionMessage from '../../components/lesson/CompletionMessage.vue';
import { leaveTo } from '../../router/leave.js';
import { pauseTyping, typingPaused, isTypingExercise, TYPING_PAUSE_MIN } from '../../data/learning/typingPause.js';
import WordBank from '../../components/lesson/WordBank.vue';
import MatchPairs from '../../components/lesson/MatchPairs.vue';
import KeepGoing from '../../components/lesson/KeepGoing.vue';
import TipStep from '../../components/lesson/TipStep.vue';
import { answerText, insertTips } from '../../data/learning/tip.js';
import { nextMissStreak, keepGoingStep, pendingRetries, startCorrectionRound } from '../../data/learning/keepGoing.js';
import { buildLessonPlan, mistakeRetry, checkWordBank, BADGE, splitNote } from '../../data/learning/lessonPlan.js';
import { answerOf } from '../../data/learning/promptHints.js';

import { useAuthStore } from '../../stores/auth';
import { useEnergyStore } from '../../stores/energy';
import { loadLessonData, completeLesson } from '../../api/lessonApi.js';
import { t as tr } from '../../i18n/index.js'
import { mistakeLog, mistakeWord } from '../../data/learning/mistakes.js';

/** Después de mostrar el resultado, los toques de este lapso no avanzan (doble toque en Verificar). */
const RESULT_LOCK_MS = 450;

export default {
    name: 'Lesson',
    components: {
        SkipTypingSheet, Card, Header, FeedbackModal, WarningModal, ExitConfirmModal,
        ProcessedText, WordHint, PronunciationTooltip, ExerciseImage, CompletionMessage, NoEnergyModal, WordBank, MatchPairs, KeepGoing, TipStep
    },
    props: {
        unitId: {
            type: [String, Number],
            required: true
        }
    },
    setup() {
        const energyStore = useEnergyStore();
        return { energyStore };
    },
    data() {
        return {
            resultShownAt: 0,       // cuándo apareció el resultado (contra doble toque)
            // Carga
            dataLoading: true,

            // Datos de la lección
            currentQuestion: 1,
            selectedAnswer: null,
            textAnswer: '',
            wordBankSel: [],
            matchMistakes: 0, // errores en "Selecciona los pares"
            showResult: false,
            isAnswerCorrect: false,
            currentExercises: [],
            currentLevel: {},
            currentUnit: {},
            unitVocabulary: {},

            authStore: useAuthStore(),
            lessonInProgress: false,

            // Modales
            showFeedbackModal: false,
            showWarningModal: false,
            showExitConfirmModalFlag: false,
            feedbackTitle: '',
            feedbackMessage: '',

            // Métricas
            isVerifying: false,
            correctAnswersCount: 0,
            screenHeight: 0,
            lessonStartTime: null,
            lessonTime: 0,
            earnedExp: 0,

            // Energía
            showNoEnergyModal: false,
            noEnergyModalType: 'depleted',
            requiredEnergyForLesson: 10,
            energyCheckInterval: null,
            pendingSync: false,

            // Secuencia (lessonPlan.js): cuántos pasos tenía el plan (sin repeticiones de errores),
            // aciertos al primer intento y XP de los ejercicios de la base
            plannedCount: 0,
            showSkipSheet: false,
            typingPauseMin: TYPING_PAUSE_MIN,
            firstTryCorrect: 0,
            authoredPoints: 0,
            wordHintVisible: false,   // mensaje «Toca las palabras subrayadas…» (lo decide ProcessedText)

            // keepGoing (src/data/learning/keepGoing.js)
            missStreak: 0,      // errores seguidos
            keepGoing: null,    // 'cheer' · 'correct' · null
        };
    },
    computed: {
        /** Primera lección del curso (nivel 1, unidad 1): ahí sale el mensaje «Toca las palabras subrayadas…». */
        firstLessonOfCourse() {
            return Number(this.currentLevel?.levelNum) === 1 && Number(this.currentUnit?.unitNum) === 1;
        },
        // Globo: la aclaración entre paréntesis va en letra chica debajo (splitNote)
        // Respuesta en el idioma: con varias formas («¿cómo estás?»), la pista enseña la que se pide
        bubbleAnswer() {
            return answerOf(this.currentExercise);
        },
        bubble() {
            const ex = this.currentExercise || {};
            return ex.note ? { text: ex.answer, note: ex.note } : splitNote(ex.answer);
        },
        reportContext() {
            if (!this.showFeedbackModal) return null;
            return exerciseReport(this.currentExercise,
                { selected: this.selectedAnswer, text: this.textAnswer, bankSel: this.wordBankSel });
        },
        currentExercise() {
            return this.currentExercises[this.currentQuestion - 1] || {};
        },
        currentUnitVocabulary() {
            const vocab = this.unitVocabulary;
            if (!vocab) return [];
            if (Array.isArray(vocab)) return vocab;
            if (typeof vocab === 'object') {
                return Object.keys(vocab).map(key => ({
                    word: key,
                    pronunciation: vocab[key].pronunciation || '',
                    translation: vocab[key].translation || '',
                    example: vocab[key].example || '',
                    breakdown: vocab[key].breakdown || ''
                }));
            }
            return [];
        },
        /** Ejercicios calificados (sin los pasos «Un consejo»). */
        gradedCount() {
            return this.currentExercises.filter(e => e.type !== 'tip').length;
        },
        badgeInfo() {
            if (this.currentExercise.freeRound) return { label: tr('js.LessonView.correccionSinGastarEnergia'), icon: '⟲', cls: 'text-azul-maya' };
            switch (this.currentExercise.badge) {
                case BADGE.NEW: return { label: tr('js.LessonView.palabraNueva'), icon: '✦', cls: 'text-fuchsia-300' };
                case BADGE.REVIEW: return { label: tr('js.LessonView.repaso'), icon: '↻', cls: 'text-turquesa' };
                case BADGE.MISTAKE: return { label: tr('js.LessonView.errorAnterior'), icon: '⟲', cls: 'text-amber-400' };
                default: return null;
            }
        },
        containerClasses() {
            if (this.screenHeight <= 658) return 'md:pt-[1%] md:py-[10%]';
            return 'md:pt-[15%] md:pb-[20%]';
        },
    },

    async created() {
        resetWordHint();
        await this.fetchLessonData();
        await this.energyStore.initializeEnergy(this.authStore.user?.id || 1);
        this.setupPageReloadPrevention();
        this.checkEnergyBeforeLesson();
    },

    beforeUnmount() {
        this.cleanupPageReloadPrevention();
        if (this.energyCheckInterval) {
            clearInterval(this.energyCheckInterval);
            this.energyCheckInterval = null;
        }
        this.lessonInProgress = false;
    },

    methods: {
        // Estado visual de una opción (estilos .tl-choice en src/style.css)
        choiceState(index) {
            const ex = this.currentExercise;
            if (this.showResult && index === ex.correctAnswer) return 'is-correct';
            if (this.showResult && index === this.selectedAnswer) return 'is-wrong';
            return this.selectedAnswer === index ? 'is-selected' : '';
        },
        shuffleExerciseOptions(exercises) {
            return exercises.map(ex => {
                if (ex.type !== 'multiple-choice' || !Array.isArray(ex.options)) return ex;
                const correctOption = ex.options[ex.correctAnswer];
                const shuffled = [...ex.options].sort(() => Math.random() - 0.5);
                return {
                    ...ex,
                    options: shuffled,
                    correctAnswer: shuffled.indexOf(correctOption)
                };
            });
        },

        async fetchLessonData() {
            this.dataLoading = true;
            try {
                const data = await loadLessonData(this.unitId);
                this.currentUnit = data.currentUnit || {};
                this.currentLevel = data.currentLevel || {};
                this.unitVocabulary = data.vocabulary || {};
                const authored = this.shuffleExerciseOptions(data.currentExercises || []);
                this.authoredPoints = authored.reduce((t, ex) => t + (ex.points || 15), 0);
                // Secuencia tipo Duolingo: palabra nueva → reconocerla → ejercicios + repaso → armar frases
                this.currentExercises = buildLessonPlan({
                    exercises: authored,
                    vocabulary: data.vocabulary,
                    review: data.reviewVocabulary || [],
                    extra: data.extraVocabulary || [],
                    languageName: this.authStore.selectedLangObj?.langName || tr('js.LessonView.laLengua'),
                });
                this.plannedCount = this.currentExercises.length;
            } catch (err) {
                console.error('[LessonView] fetchLessonData:', err);
            } finally {
                this.dataLoading = false;
            }
        },

        startLesson() {
            this.lessonInProgress = true;
            this.lessonStartTime = Date.now();
            this.startEnergyMonitoring();
            this.skipPausedTyping();
        },

        /** «No puedo escribir ahora»: no cuenta como error ni gasta energía; sale del desempeño de la lección. */
        skipTyping() {
            this.showSkipSheet = true;
        },
        /** Confirmado en la hoja: pausa los de escribir 15 min y quita este sin calificarlo. */
        confirmSkipTyping() {
            this.showSkipSheet = false;
            pauseTyping();
            this.dropCurrentExercise();
            this.skipPausedTyping();
        },
        /** Quita el ejercicio actual sin calificarlo (el siguiente ocupa su lugar). */
        dropCurrentExercise() {
            const ex = this.currentExercise;
            if (!ex.isRetry) this.plannedCount = Math.max(0, this.plannedCount - 1);
            this.currentExercises.splice(this.currentQuestion - 1, 1);
            this.textAnswer = '';
            if (this.currentQuestion > this.currentExercises.length) {
                this.completeCurrentUnit();
                this.lessonInProgress = false;
            }
        },
        /** Con la pausa activa, los de escribir se saltan solos. */
        skipPausedTyping() {
            while (this.lessonInProgress && typingPaused() && isTypingExercise(this.currentExercise)) {
                this.dropCurrentExercise();
            }
        },

        selectAnswer(index) {
            if (!this.showResult) {
                this.selectedAnswer = index;
            }
        },

        async verifyAnswer() {
            if (this.isVerifying) return;
            this.isVerifying = true;

            if (this.showResult) {
                this.continueFromModal();
                this.isVerifying = false;
                return;
            }

            this.showResult = true;

            if (this.currentExercise.type === 'multiple-choice') {
                this.isAnswerCorrect = this.selectedAnswer === this.currentExercise.correctAnswer;
            } else if (this.currentExercise.type === 'fill-blank') {
                const correct = this.currentExercise.correctAnswer;
                const clean = s => s?.toString().toLowerCase().trim();
                if (Array.isArray(correct)) {
                    this.isAnswerCorrect = correct.some(c => clean(c) === clean(this.textAnswer));
                } else {
                    this.isAnswerCorrect = clean(correct) === clean(this.textAnswer);
                }
            } else if (this.currentExercise.type === 'word-bank') {
                const tiles = this.currentExercise.tiles || [];
                this.isAnswerCorrect = checkWordBank(this.wordBankSel.map(i => tiles[i]), this.currentExercise.accepted);
            } else if (this.currentExercise.type === 'match') {
                this.isAnswerCorrect = this.matchMistakes === 0;
            }

            // Repaso de errores: qué palabra del vocabulario se falló o acertó (src/data/learning/mistakes.js)
            this._mistakes?.note(mistakeWord(this.currentExercise, this.currentUnitVocabulary), this.isAnswerCorrect);

            // Lo que se falla se repite al final de la lección, una vez ("Error anterior")
            // Con lo que respondió (chosen), por si después sale «Un consejo» en la ronda de corrección
            if (!this.isAnswerCorrect && !this.currentExercise.isRetry) {
                const tiles = this.currentExercise.tiles || [];
                const chosen = answerText(this.currentExercise, {
                    selected: this.selectedAnswer, text: this.textAnswer, tiles: this.wordBankSel.map(i => tiles[i]),
                });
                this.currentExercises.push({ ...mistakeRetry(this.currentExercise), chosen });
            }
            if (this.isAnswerCorrect && !this.currentExercise.isRetry) this.firstTryCorrect++;
            this.missStreak = nextMissStreak(this.missStreak, this.isAnswerCorrect);

            // Pares con errores: la energía ya se descontó en cada par equivocado (onMatchMiss).
            // Ronda de corrección (keepGoing): no gasta energía.
            const chargedPerMiss = this.currentExercise.type === 'match' && this.matchMistakes > 0;
            const energyResult = chargedPerMiss || this.currentExercise.freeRound
                ? { streak: 0 }
                : await this.energyStore.consumeForExercise(this.isAnswerCorrect);

            if (this.isAnswerCorrect) this.correctAnswersCount++;

            if (this.energyStore.currentEnergy <= 0 && this.lessonInProgress) {
                this.lessonInProgress = false;
                if (this.energyCheckInterval) {
                    clearInterval(this.energyCheckInterval);
                    this.energyCheckInterval = null;
                }
                this.showFeedback(
                    this.isAnswerCorrect ? tr('js.LessonView.buenTrabajo') : tr('js.LessonView.intentaloDeNuevo'),
                    this.currentExercise.explanation || ''
                );
                setTimeout(() => this.handleEnergyDepleted(), 100);
                this.isVerifying = false;
                return;
            }

            const streakBonus = energyResult.streak >= 3 ? '' : '';
            if (this.currentExercise.type === 'match') {
                // Al terminar los pares: mensaje de ánimo (los pares ya se revisaron uno por uno)
                const n = this.matchMistakes;
                if (!motivationOn.value) {
                    // Mensajes de motivación apagados (Preferencias): solo el resultado
                    this.showFeedback(n === 0 ? 'Correcto' : 'Pares completos', n === 0 ? '' : `Errores: ${n}`);
                } else if (n === 0) {
                    const titles = [tr('js.LessonView.buenTrabajo'), tr('js.LessonView.excelente'), tr('js.LessonView.muyBien'), tr('js.LessonView.loHicistePerfecto')];
                    this.showFeedback(titles[Math.floor(Math.random() * titles.length)], tr('js.LessonView.queBuenOjo'));
                } else {
                    this.showFeedback(tr('js.LessonView.loLograste'),
                        tr('js.LessonView.equivocarseTambienEsParteDe'));
                }
            } else if (this.isAnswerCorrect) {
                this.showFeedback(tr('js.LessonView.buenTrabajo'),
                    (this.currentExercise.explanation || 'Respuesta correcta.') + streakBonus);
            } else {
                const accepted = this.currentExercise.type === 'word-bank' ? this.currentExercise.accepted?.[0] : null;
                this.showFeedback(tr('js.LessonView.intentaloDeNuevo'),
                    accepted
                        ? `Respuesta correcta: ${accepted}`
                        : (this.currentExercise.explanation || tr('js.LessonView.laRespuestaNoEsCorrecta')));
            }

            this.isVerifying = false;
        },

        /** Par equivocado en "Selecciona los pares": es un error, baja la energía como cualquier respuesta mal. */
        async onMatchMiss() {
            if (!this.lessonInProgress || this.currentExercise.freeRound) return;
            await this.energyStore.consumeForExercise(false);
            if (this.energyStore.currentEnergy <= 0 && this.lessonInProgress) {
                this.lessonInProgress = false;
                if (this.energyCheckInterval) {
                    clearInterval(this.energyCheckInterval);
                    this.energyCheckInterval = null;
                }
                setTimeout(() => this.handleEnergyDepleted(), 100);
            }
        },
        /** Terminó "Selecciona los pares": se califica (errores → se repite al final) y muestra el mensaje; «Entendido» avanza. */
        async onMatchDone(mistakes) {
            this.matchMistakes = mistakes;
            await this.verifyAnswer();
            if (this.lessonInProgress && !this.showFeedbackModal) this.continueFromModal();
        },
        continueFromModal() {
            // Doble toque: el segundo toque (en Verificar o en «Entendido», que aparece en el mismo lugar)
            // no debe saltarse el resultado recién mostrado
            if (this.lessonInProgress && Date.now() - this.resultShownAt < RESULT_LOCK_MS) return;
            if (!this.lessonInProgress) { this.closeFeedbackModal(); return; }
            this.closeFeedbackModal();

            // keepGoing: antes del siguiente ejercicio, ánimo o ronda de corrección
            const idx = this.currentQuestion - 1;
            const step = keepGoingStep(this.missStreak, {
                pendingRetries: pendingRetries(this.currentExercises, idx),
                correcting: !!this.currentExercise.freeRound,
                cheer: motivationOn.value,
                remaining: this.currentQuestion < this.currentExercises.length,
            });
            if (step) {
                this.keepGoing = step;
                return;
            }
            this.advance();
        },
        /** Siguiente ejercicio (o fin de la lección). */
        advance() {
            this.currentQuestion++;
            this.selectedAnswer = null;
            this.textAnswer = '';
            this.wordBankSel = [];
            this.matchMistakes = 0;
            this.showResult = false;
            this.isAnswerCorrect = false;

            if (this.currentQuestion > this.currentExercises.length) {
                this.completeCurrentUnit();
                this.lessonInProgress = false;
                return;
            }
            this.skipPausedTyping();
        },
        /** Terminó «Un consejo»: no cuenta en aciertos ni gasta energía; sigue el ejercicio fallado. */
        onTipDone() {
            this.advance();
        },
        /** Cerró el aviso de keepGoing: en la ronda de corrección, los fallados pasan a ser los siguientes. */
        onKeepGoing() {
            if (this.keepGoing === 'correct') {
                const idx = this.currentQuestion - 1;
                // Los fallados pasan a ser los siguientes, cada uno con «Un consejo» antes si se puede armar
                this.currentExercises = insertTips(startCorrectionRound(this.currentExercises, idx), idx, this.currentUnitVocabulary);
                this.missStreak = 0;
            }
            this.keepGoing = null;
            this.advance();
        },

        async completeCurrentUnit() {
            this.lessonTime = this.lessonStartTime
                ? Math.floor((Date.now() - this.lessonStartTime) / 1000)
                : 0;

            // Desempeño = aciertos al primer intento sobre los pasos del plan (las repeticiones de errores no cuentan)
            const performance = this.plannedCount > 0
                ? this.firstTryCorrect / this.plannedCount
                : 1.0;

            const earnedPoints = this.calculateEarnedPoints();
            this._mistakes?.send();

            try {
                const result = await completeLesson({
                    unitId: this.currentUnit.id,
                    levelId: this.currentLevel.id,
                    performance,
                    earnedExp: earnedPoints,
                    correctAns: this.firstTryCorrect,
                    totalExerc: this.plannedCount,
                    timeSeconds: this.lessonTime,
                });

                this.earnedExp = result.xpEarned ?? earnedPoints;
                this.pendingSync = result.offline === true;

                if (result.offline) {
                    this.showFeedback(tr('js.LessonView.leccionCompletada'), tr('js.LessonView.sinConexionTuAvanceSe'));
                } else if (result.wasAlreadyCompleted) {
                    this.showFeedback(tr('js.LessonView.leccionRepasada'), motivationOn.value ? tr('js.LessonView.frescoComoUnaLechuga') : '');
                } else {
                    this.showFeedback(tr('js.LessonView.leccionCompletada'), tr('js.LessonView.hasDesbloqueadoNuevasUnidades'));
                }
            } catch (err) {
                console.error('[LessonView] completeCurrentUnit:', err);
                this.earnedExp = earnedPoints;
            }
        },

        // XP = puntos de los ejercicios de la base × desempeño. Los pasos generados (palabra nueva, repaso,
        // armar frase) no suman XP propia: así la XP por nivel sigue igual que antes (UserLevelService).
        calculateEarnedPoints() {
            const performance = this.plannedCount > 0 ? this.firstTryCorrect / this.plannedCount : 1;
            return Math.round(this.authoredPoints * performance);
        },

        checkEnergyBeforeLesson() {
            const current = this.energyStore.currentEnergy;
            if (current >= this.requiredEnergyForLesson) {
                this.startLesson();
                return true;
            }
            this.noEnergyModalType = current === 0 ? 'depleted' : 'insufficient';
            this.showNoEnergyModal = true;
            return false;
        },

        startEnergyMonitoring() {
            if (this.energyCheckInterval) clearInterval(this.energyCheckInterval);
            this.energyCheckInterval = setInterval(() => {
                if (this.energyStore.currentEnergy <= 0 && this.lessonInProgress && !this.showNoEnergyModal) {
                    this.handleEnergyDepleted();
                }
            }, 2000);
        },

        handleEnergyDepleted() {
            if (this.showNoEnergyModal) return;
            this.lessonInProgress = false;
            if (this.energyCheckInterval) {
                clearInterval(this.energyCheckInterval);
                this.energyCheckInterval = null;
            }
            this.closeFeedbackModal();
            this.noEnergyModalType = 'depleted';
            this.showNoEnergyModal = true;
        },

        handleEnergyClick() {
            const e = this.energyStore.energyForHeader;
            // alert(`Energía: ${e.current}/${e.max}⚡\nRacha: ${e.streak}`);
        },

        handleEnergyModalReturn() {
            this.showNoEnergyModal = false;
            this.lessonInProgress = false;
            if (this.energyCheckInterval) { clearInterval(this.energyCheckInterval); this.energyCheckInterval = null; }
            leaveTo(this.$router, `/app/nivel/${this.currentLevel.id}`);
        },

        handlePracticeForEnergy() {
            this.showNoEnergyModal = false;
            leaveTo(this.$router, '/app');
        },

        closeNoEnergyModal() {
            this.showNoEnergyModal = false;
            if (this.noEnergyModalType === 'insufficient') {
                this.lessonInProgress = true;
                if (!this.lessonStartTime) this.lessonStartTime = Date.now();
                this.startEnergyMonitoring();
            }
            if (this.energyStore.currentEnergy <= 0) {
                leaveTo(this.$router, `/app/nivel/${this.currentLevel.id}`);
            }
        },

        showFeedback(title, message) {
            this.feedbackTitle = title;
            this.feedbackMessage = message;
            this.showFeedbackModal = true;
            this.resultShownAt = Date.now();
        },
        closeFeedbackModal() { this.showFeedbackModal = false; },
        closeWarningModal() { this.showWarningModal = false; },
        showExitConfirmModal() { this.showExitConfirmModalFlag = true; },
        closeExitConfirmModal() { this.showExitConfirmModalFlag = false; },
        confirmExitLesson() { this.closeExitConfirmModal(); leaveTo(this.$router, `/app/nivel/${this.currentLevel.id}`); },
        endSession() { this.closeWarningModal(); leaveTo(this.$router, `/app/nivel/${this.currentLevel.id}`); },

        setupPageReloadPrevention() {
            window.addEventListener('keydown', this.preventReloadKeys);
            window.addEventListener('beforeunload', this.preventUnload);
            window.addEventListener('resize', this.updateHeight);
        },
        cleanupPageReloadPrevention() {
            window.removeEventListener('keydown', this.preventReloadKeys);
            window.removeEventListener('beforeunload', this.preventUnload);
            window.removeEventListener('resize', this.updateHeight);
        },
        preventReloadKeys(e) {
            if ((e.key === 'F5' || (e.ctrlKey && e.key === 'r')) && this.lessonInProgress) {
                e.preventDefault();
                this.showWarningModal = true;
            }
        },
        preventUnload(e) {
            if (this.lessonInProgress) {
                e.preventDefault();
                e.returnValue = tr('js.LessonView.estasSeguroDeQueQuieres');
                return e.returnValue;
            }
        },
        updateHeight() { this.screenHeight = window.innerHeight; },
    },
    mounted() {
        this._mistakes = mistakeLog();
        this.updateHeight();
    }
};
</script>