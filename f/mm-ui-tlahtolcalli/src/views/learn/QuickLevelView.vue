<template>
    <div class="text-white pt-[10%] flex flex-col -mx-2  md:mx-[-50%]" :class="containerClasses">
        <!-- Header con título dinámico - SOLO se muestra durante la lección -->
        <Header v-if="currentQuestion <= quickExercises.length" variant="lesson" :title="levelNum ? $t('QuickLevelView.nivelRapido0', [levelNum]) : $t('QuickLevelView.nivelRapido')"
            :subtitle="$t('QuickLevelView.n0De1EjerciciosCompletados', [completedExercises, totalExercises])"
            :progressCurrent="completedExercises" :progressTotal="totalExercises" :backRoute="`/app/nivel/${levelId}`"
            @exit-lesson="showExitConfirmModal" @energy-click="handleEnergyClick" />

        <!-- Loading inicial -->
        <div v-if="dataLoading" class="flex items-center justify-center h-64">
            <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-white"></div>
        </div>

        <!-- Contenido -->
        <div v-else class="flex-1 flex items-center justify-center md:mt-[9%] overflow-hidden">

            <!-- contenedor flex columna -->
            <div class="flex flex-col w-full items-center">
                <div class="w-full">
                    <!-- QUESTION DESKTOP -->
                    <h1 class="hidden md:block text-3xl ml-20 font-bold mb-4">{{ currentExercise.question }}</h1>
                </div>

                <div class="w-full max-w-2xl md:max-w-4xl">
                    <!-- Mostrar ejercicio actual -->
                    <Card v-if="currentQuestion <= quickExercises.length">
                        <!-- QUESTION MOBILE -->
                        <h2 class="md:hidden block text-xl font-semibold mb-4">{{ currentExercise.question }}</h2>

                        <div class="md:flex md:gap-2 md:px-10 md:py-3 md:scale-125">
                            <!-- Imagen placeholder -->
                            <div class="flex ml-2 md:justify-center mb-3 md:mb-0 md:w-1/3">

                                <ExerciseImage :characterName="currentExercise.character"
                                    :imageState="!showResult || isAnswerCorrect" :showAnswer="!!currentExercise.answer"
                                    :altText="$t('QuickLevelView.personaje0', [currentExercise.character])" />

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
                                                    :vocabulary="currentLevelVocabulary"
                                                    :exercise-type="currentExercise.type" :note="bubble.note" :answer="bubbleAnswer" />
                                                <span v-if="bubble.note" class="block mt-1 text-xs md:text-[13px] font-normal text-gray-400">{{ bubble.note }}</span>
                                            </p>
                                        </div>
                                    </div>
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
                                                    :vocabulary="currentLevelVocabulary"
                                                    :exercise-type="currentExercise.type" :note="bubble.note" :answer="bubbleAnswer" />
                                                <span v-if="bubble.note" class="block mt-1 text-xs md:text-[13px] font-normal text-gray-400">{{ bubble.note }}</span>
                                            </p>
                                        </div>
                                    </div>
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
                                        :placeholder="currentExercise.placeholder || $t('QuickLevelView.escribeTuRespuesta')"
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
                                        {{ $t('QuickLevelView.noPuedoEscribirAhora') }}
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Botón de verificación -->
                        <div class="tl-kb fixed bottom-0 left-0 right-0 p-5 max-w-2xl mx-auto md:max-w-none md:z-40 md:p-4 md:pointer-events-none"  
                            :class="{ 'md:hidden': showFeedbackModal }">
                            <div class="md:max-w-2xl md:mx-auto md:p-[4px] md:flex md:justify-end">  <!-- mismo lugar y ancho que «Entendido» (FeedbackModal) -->
                                <button @click="verifyAnswer" :disabled="isVerifying || (currentExercise.type === 'multiple-choice' && selectedAnswer === null) ||
                                    (currentExercise.type === 'fill-blank' && !textAnswer) ||
                                    (currentExercise.type === 'word-bank' && !wordBankSel.length)"
                                    class="w-full md:w-48 md:pointer-events-auto bg-turquesa-deep hover:bg-turquesa-deeper text-white py-5 md:py-3 px-8 rounded-lg disabled:bg-line disabled:text-stone-500 text-lg font-medium">
                                    {{ showResult ? $t('QuickLevelView.continuar') : $t('QuickLevelView.verificar') }}
                                </button>
                            </div>
                        </div>

                        <FeedbackModal :show="showFeedbackModal" :title="feedbackTitle" :message="feedbackMessage"
                            :is-correct="isAnswerCorrect" :report-context="reportContext" @continue="continueFromModal" />
                    </Card>

                    <!-- Mensaje de finalización - DISEÑO QUICKLEVEL -->
                    <CompletionMessage v-if="currentQuestion > quickExercises.length" :title="$t('QuickLevelView.nivelRapidoCompletado')"
                        :back-route="afterQuickRoute" :show-stats="true"
                        :correct-answers-count="correctAnswersCount" :total-exercises="totalExercises"
                        :performance="performance" :lesson-time="lessonTime" :show-unlock-section="true"
                        :unlocked-next-level-unit="unlockedNextLevelUnit" :next-level-id="nextLevelId" :next-level-num="nextLevelNum"
                        :pending-sync="pendingSync" />
                </div>
            </div>
        </div>

        <!-- MODALES COMPONENTES -->
        <WarningModal :show="showWarningModal" @close="closeWarningModal" @confirm="endSession" />
        <ExitConfirmModal :show="showExitConfirmModalFlag" @close="closeExitConfirmModal"
            @confirm="confirmExitLesson" />
        <SkipTypingSheet :show="showSkipSheet" :minutes="typingPauseMin" @undo="showSkipSheet = false" @confirm="confirmSkipTyping" />

        <NoEnergyModal :show="showNoEnergyModal" :modal-type="noEnergyModalType"
            :current-energy="energyStore.currentEnergy" :max-energy="energyStore.maxEnergy"
            :required-energy="requiredEnergyForLesson"
            :recovery-time="energyStore.getRecoveryTime(requiredEnergyForLesson)" :redirect-to="`/app/nivel/${levelId}`"
            @return="handleEnergyModalReturn" @practice="handlePracticeForEnergy" @close="closeNoEnergyModal" />
    </div>
</template>

<script>
import Card from '../../components/ui/Card.vue';
import Header from '../../components/layout/vHeader.vue';
import FeedbackModal from '../../components/lesson/FeedbackModal.vue';
import { exerciseReport } from '../../data/app/report.js';
import WarningModal from '../../components/ui/WarningModal.vue';
import ExitConfirmModal from '../../components/lesson/ExitConfirmModal.vue';
import NoEnergyModal from '../../components/lesson/NoEnergyModal.vue';
import SkipTypingSheet from '../../components/lesson/SkipTypingSheet.vue';
import ProcessedText from '../../components/lesson/ProcessedText.vue';
import ExerciseImage from '../../components/lesson/ExerciseImage.vue';
import CompletionMessage from '../../components/lesson/CompletionMessage.vue';
import { leaveTo } from '../../router/leave.js';
import { pauseTyping, typingPaused, isTypingExercise, TYPING_PAUSE_MIN } from '../../data/learning/typingPause.js';
import WordBank from '../../components/lesson/WordBank.vue';
import { checkWordBank, completeChoices, vocabList, splitNote } from '../../data/learning/lessonPlan.js';
import { answerOf } from '../../data/learning/promptHints.js';

import { useAuthStore } from '../../stores/auth';
import { useEnergyStore } from '../../stores/energy';
import { getLevels, getUnits, getQuickExercises, getVocabulary } from '../../data/learning/learning.js';
import { completeQuickLevel } from '../../api/lessonApi.js';
import { t as tr } from '../../i18n/index.js'
import { mistakeLog, mistakeWord } from '../../data/learning/mistakes.js';

/** Después de mostrar el resultado, los toques de este lapso no avanzan (doble toque en Verificar). */
const RESULT_LOCK_MS = 450;

export default {
    name: 'QuickLevel',
    components: {
        SkipTypingSheet, Card, Header, FeedbackModal, WarningModal, ExitConfirmModal,
        NoEnergyModal, ProcessedText, ExerciseImage, CompletionMessage, WordBank
    },
    props: {
        levelId: {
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
            isVerifying: false,
            dataLoading: true,
            currentQuestion: 1,
            selectedAnswer: null,
            textAnswer: '',
            wordBankSel: [],
            showResult: false,
            isAnswerCorrect: false,
            quickExercises: [],
            levelVocabulary: [],
            authStore: useAuthStore(),
            lessonInProgress: false,
            showFeedbackModal: false,
            showWarningModal: false,
            showExitConfirmModalFlag: false,
            feedbackTitle: '',
            feedbackMessage: '',
            correctAnswersCount: 0,
            completedExercises: 0,
            showSkipSheet: false,
            typingPauseMin: TYPING_PAUSE_MIN,
            unlockedNextLevelUnit: false,
            nextLevelOpen: false,     // el siguiente nivel quedó (o ya estaba) desbloqueado
            pendingSync: false,
            nextLevelId: null,
            nextLevelNum: null,
            levelNum: null,
            performance: 0,
            screenHeight: 0,
            lessonStartTime: null,
            lessonTime: 0,
            showNoEnergyModal: false,
            noEnergyModalType: 'depleted',
            requiredEnergyForLesson: 10,
            energyCheckInterval: null,
        };
    },
    computed: {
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
            return this.quickExercises[this.currentQuestion - 1] || {};
        },
        totalExercises() {
            return this.quickExercises.length;
        },
        /** Al terminar: al nivel que se desbloqueó; si no se abrió (o sin conexión), de vuelta a este nivel. */
        afterQuickRoute() {
            return this.nextLevelOpen && this.nextLevelId ? `/app/nivel/${this.nextLevelId}` : `/app/nivel/${this.levelId}`;
        },
        currentLevelVocabulary() {
            return this.levelVocabulary;
        },
        containerClasses() {
            if (this.screenHeight <= 658) return 'md:pt-[1%] md:py-[10%]';
            return 'md:pt-[15%] md:pb-[20%]';
        }
    },

    async created() {
        await this.loadQuickLevelData();
        await this.energyStore.initializeEnergy(this.authStore.user?.id || 1);
        if (!this.checkEnergyBeforeLesson()) return;
        this.setupPageReloadPrevention();
        this.lessonStartTime = Date.now();
        this.lessonInProgress = true;
        this.startEnergyMonitoring();
        this.skipPausedTyping();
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

        async loadQuickLevelData() {
            this.dataLoading = true;
            try {
                const levelId = Number(this.levelId);
                getLevels().then(levels => {
                    this.levelNum = levels.find(l => l.id === levelId)?.levelNum || null;
                }).catch(() => {});
                const exercises = await getQuickExercises(levelId, 6);
                this.quickExercises = this.shuffleExerciseOptions(exercises);
                const units = await getUnits(levelId);
                const vocabRequests = units.map(u => getVocabulary(u.id).catch(() => ({})));
                const vocabResults = await Promise.all(vocabRequests);
                const combined = {};
                vocabResults.forEach(obj => Object.assign(combined, obj));
                this.levelVocabulary = Object.keys(combined).map(key => ({
                    word: key,
                    translation: combined[key].translation || '',
                    pronunciation: combined[key].pronunciation || '',
                    example: combined[key].example || '',
                    breakdown: combined[key].breakdown || ''
                }));
                // Siempre 4 opciones y signos de pregunta uniformes (src/data/learning/lessonPlan.js)
                this.quickExercises = this.quickExercises.map(ex => completeChoices(ex, vocabList(this.levelVocabulary)));
            } catch (err) {
                console.error('[QuickLevelView] loadQuickLevelData:', err);
            } finally {
                this.dataLoading = false;
            }
        },

        selectAnswer(index) {
            if (!this.showResult) {
                this.selectedAnswer = index;
            }
        },

        async verifyAnswer() {
            if (this.isVerifying) return;   // doble toque mientras se califica
            if (this.showResult) {
                this.continueFromModal();
                return;
            }
            this.isVerifying = true;
            try {
                await this.gradeAnswer();
            } finally {
                this.isVerifying = false;
            }
        },

        async gradeAnswer() {
            this.showResult = true;

            if (this.currentExercise.type === 'multiple-choice') {
                this.isAnswerCorrect = this.selectedAnswer === this.currentExercise.correctAnswer;
            } else if (this.currentExercise.type === 'fill-blank') {
                const correct = this.currentExercise.correctAnswer;
                const clean = s => s?.toString().toLowerCase().trim();
                this.isAnswerCorrect = Array.isArray(correct)
                    ? correct.some(c => clean(c) === clean(this.textAnswer))
                    : clean(correct) === clean(this.textAnswer);
            } else if (this.currentExercise.type === 'word-bank') {
                const tiles = this.currentExercise.tiles || [];
                this.isAnswerCorrect = checkWordBank(this.wordBankSel.map(i => tiles[i]), this.currentExercise.accepted);
            }

            this._mistakes?.note(mistakeWord(this.currentExercise, this.currentLevelVocabulary), this.isAnswerCorrect);
            const energyResult = await this.energyStore.consumeForExercise(this.isAnswerCorrect);
            if (this.isAnswerCorrect) this.correctAnswersCount++;

            if (this.energyStore.currentEnergy <= 0 && this.lessonInProgress) {
                this.lessonInProgress = false;
                if (this.energyCheckInterval) { clearInterval(this.energyCheckInterval); this.energyCheckInterval = null; }
                this.showFeedback(
                    this.isAnswerCorrect ? tr('js.QuickLevelView.correcto') : 'Incorrecto',
                    this.currentExercise.explanation || ''
                );
                setTimeout(() => this.handleEnergyDepleted(), 100);
                return;
            }

            const streakBonus = energyResult.streak >= 3 ? '' : '';
            if (this.isAnswerCorrect) {
                this.showFeedback(tr('js.QuickLevelView.correcto'), (this.currentExercise.explanation || 'Buen trabajo.') + streakBonus);
            } else {
                this.showFeedback('Incorrecto', this.currentExercise.explanation || 'Sigue practicando.');
            }
        },

        continueFromModal() {
            // Doble toque: el segundo toque (en Verificar o en «Entendido», que aparece en el mismo lugar)
            // no debe saltarse el resultado recién mostrado
            if (this.lessonInProgress && Date.now() - this.resultShownAt < RESULT_LOCK_MS) return;
            if (!this.lessonInProgress) { this.closeFeedbackModal(); return; }
            this.closeFeedbackModal();
            this.completedExercises++;
            this.currentQuestion++;
            this.selectedAnswer = null;
            this.textAnswer = '';
            this.wordBankSel = [];
            this.showResult = false;
            this.isAnswerCorrect = false;

            if (this.currentQuestion > this.quickExercises.length) {
                this.completeQuickLevel();
                this.lessonInProgress = false;
                return;
            }
            this.skipPausedTyping();
        },

        /** «No puedo escribir ahora»: no cuenta como error ni gasta energía; sale del total del nivel. */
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
        dropCurrentExercise() {
            this.quickExercises.splice(this.currentQuestion - 1, 1);
            this.textAnswer = '';
            if (this.currentQuestion > this.quickExercises.length) {
                this.completeQuickLevel();
                this.lessonInProgress = false;
            }
        },
        skipPausedTyping() {
            while (this.lessonInProgress && typingPaused() && isTypingExercise(this.currentExercise)) {
                this.dropCurrentExercise();
            }
        },

        async completeQuickLevel() {
            this._mistakes?.send();
            this.lessonTime = this.lessonStartTime
                ? Math.floor((Date.now() - this.lessonStartTime) / 1000)
                : 0;

            this.performance = this.totalExercises > 0
                ? this.correctAnswersCount / this.totalExercises
                : 0;

            const earnedPoints = this.quickExercises
                .slice(0, this.correctAnswersCount)
                .reduce((sum, ex) => sum + (ex.points || 15), 0);

            try {
                // Usar endpoint dedicado para completar nivel completo vía QuickLevel
                const result = await completeQuickLevel({
                    levelId: this.levelId,
                    performance: this.performance,
                    earnedExp: earnedPoints,
                    correctAns: this.correctAnswersCount,
                    totalExerc: this.totalExercises,
                    timeSeconds: this.lessonTime,
                });

                // Sin conexión: se guardó para enviarse después; el siguiente nivel se abre al sincronizar
                if (result?.offline) {
                    this.pendingSync = true;
                    return;
                }

                // Caché ya invalidada en completeQuickLevel → lectura fresca
                const levels = await getLevels(true);
                const currentLevel = levels.find(l => l.id === Number(this.levelId));
                const nextLevel = currentLevel
                    ? levels.find(l => l.levelNum === currentLevel.levelNum + 1)
                    : null;

                this.nextLevelId = nextLevel?.id || null;
                this.nextLevelNum = nextLevel?.levelNum || null;
                this.unlockedNextLevelUnit = result?.nextLevelUnlocked === true;
                this.nextLevelOpen = !!nextLevel && !nextLevel.locked;
            } catch (err) {
                console.error('[QuickLevelView] completeQuickLevel:', err);
            }
        },

        checkEnergyBeforeLesson() {
            const current = this.energyStore.currentEnergy;
            if (current >= this.requiredEnergyForLesson) return true;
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
            if (this.energyCheckInterval) { clearInterval(this.energyCheckInterval); this.energyCheckInterval = null; }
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
            leaveTo(this.$router, `/app/nivel/${this.levelId}`);
        },

        handlePracticeForEnergy() {
            this.showNoEnergyModal = false;
            leaveTo(this.$router, '/app');
        },

        closeNoEnergyModal() {
            this.showNoEnergyModal = false;
            if (this.energyStore.currentEnergy <= 0) {
                leaveTo(this.$router, `/app/nivel/${this.levelId}`);
            }
        },

        showFeedback(title, message) {
            this.feedbackTitle = title; this.feedbackMessage = message; this.showFeedbackModal = true;
            this.resultShownAt = Date.now();
        },
        closeFeedbackModal() { this.showFeedbackModal = false; },
        closeWarningModal() { this.showWarningModal = false; },
        showExitConfirmModal() { this.showExitConfirmModalFlag = true; },
        closeExitConfirmModal() { this.showExitConfirmModalFlag = false; },
        confirmExitLesson() { this.closeExitConfirmModal(); leaveTo(this.$router, `/app/nivel/${this.levelId}`); },
        endSession() { this.closeWarningModal(); leaveTo(this.$router, `/app/nivel/${this.levelId}`); },

        setupPageReloadPrevention() {
            window.addEventListener('keydown', this.preventReloadKeys);
            window.addEventListener('beforeunload', this.preventUnload);
            window.addEventListener('resize', this.updateHeight);
        },
        cleanupPageReloadPrevention() {
            window.removeEventListener('keydown', this.preventReloadKeys);
            window.removeEventListener('beforeunload', this.preventUnload);
            window.removeEventListener('resize', this.updateHeight);
            if (this.energyCheckInterval) clearInterval(this.energyCheckInterval);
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
                e.returnValue = tr('js.QuickLevelView.estasSeguroDeQueQuieres');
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