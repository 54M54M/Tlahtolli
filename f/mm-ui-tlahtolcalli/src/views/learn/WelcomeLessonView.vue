<template>
    <!-- Lección de bienvenida: después de elegir idioma y antes de la primera lección.
         5 preguntas de opción múltiple de la unidad 1. No gasta energía ni guarda progreso. -->
    <div class="fixed inset-0 z-40 bg-surface-0 text-white flex flex-col overflow-y-auto overscroll-contain">

        <!-- Barra superior: solo el avance (la bienvenida no se puede saltar). Al terminar se quita, como en las lecciones -->
        <div v-if="!finished" class="shrink-0 sticky top-0 z-30 bg-surface-0 border-b border-line">
            <div class="max-w-3xl mx-auto flex items-center gap-4 px-4 py-4">
                <div class="flex-1 h-3 bg-surface-2 rounded-full overflow-hidden" role="progressbar"
                    :aria-valuenow="done" aria-valuemin="0" :aria-valuemax="exercises.length">
                    <div class="h-full bg-turquesa rounded-full transition-all duration-500"
                        :style="{ width: progress + '%' }"></div>
                </div>
                <span class="shrink-0 text-sm font-semibold text-gray-400 tabular-nums">{{ done }}/{{ exercises.length }}</span>
            </div>
        </div>

        <!-- Cargando -->
        <div v-if="stage === 'loading'" class="flex-1 flex items-center justify-center">
            <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-white"></div>
        </div>

        <!-- Presentación -->
        <div v-else-if="stage === 'intro'" class="flex-1 flex items-center justify-center px-4 py-6">
            <div class="max-w-md w-full text-center space-y-4">
                <img :src="tochIntro" :alt="$t('WelcomeLessonView.tochTeDaLaBienvenida')" class="mx-auto h-[26dvh] max-h-56 object-contain">
                <p class="text-xs tracking-widest uppercase text-turquesa font-bold">{{ $t('WelcomeLessonView.leccionDeBienvenida') }}</p>
                <h1 class="text-3xl font-bold font-display">{{ $t('WelcomeLessonView.tusPrimerasPalabrasEn0', [langName]) }}</h1>
                <p class="text-gray-400">
                    {{ $t('WelcomeLessonView.n0PreguntasRapidasParaQue', [exercises.length]) }}
                </p>
                <button @click="stage = 'quiz'"
                    class="w-full bg-turquesa-deep hover:bg-turquesa-deeper text-white py-4 rounded-lg text-lg font-semibold">
                    {{ $t('WelcomeLessonView.empezar') }}
                </button>
            </div>
        </div>

        <!-- Preguntas -->
        <div v-else-if="stage === 'quiz'" class="flex-1 flex flex-col px-4 pt-6 pb-32">
            <div class="max-w-3xl w-full mx-auto">
                <h1 class="text-xl md:text-3xl font-bold mb-6">{{ current.question }}</h1>

                <div class="flex items-start gap-3 mb-8">
                    <ExerciseImage :characterName="current.character" :imageState="!checked || correct"
                        :showAnswer="!!current.answer" :altText="$t('WelcomeLessonView.personaje0', [current.character])" />
                    <div v-if="current.answer" class="mt-6 md:mt-10 flex-1 min-w-0">
                      <div class="relative">
                        <!-- Pico (igual que en LessonView) -->
                        <div class="absolute top-1/2 -translate-y-1/2 -left-3 w-0 h-0
                            border-t-[15px] border-t-transparent
                            border-r-[25px] bg-surface-0 border border-line
                            border-b-[15px] border-b-transparent z-10"></div>
                        <div class="relative z-20 bg-surface-0 border border-line py-3 px-4 rounded-lg shadow-lg inline-block max-w-full break-words">
                            <p class="text-lg md:text-xl font-medium">
                                <ProcessedText :text="bubble.text" :language="authStore.selectedLanguage"
                                    :vocabulary="vocabulary" :exercise-type="current.type" :note="bubble.note" :answer="answerOf(current)"
                                    :hint="!checked" @hint="wordHintVisible = $event" />
                                <span v-if="bubble.note" class="block mt-1 text-xs md:text-[13px] font-normal text-gray-400">{{ bubble.note }}</span>
                            </p>
                        </div>
                      </div>
                      <WordHint :show="wordHintVisible" />
                    </div>
                </div>

                <div class="grid grid-cols-2 gap-3">
                    <button v-for="(option, i) in current.options" :key="option + i" @click="!checked && (selected = i)"
                        :disabled="checked"
                        class="tl-choice min-h-[64px] p-3 tracking-wide break-words"
                        :class="optionClass(i)">
                        {{ option }}
                    </button>
                </div>
            </div>

            <div class="tl-kb fixed bottom-0 left-0 right-0 p-5 md:p-4 bg-surface-0/95 border-t border-line md:border-gray-700" v-if="!checked">
                <div class="max-w-2xl mx-auto md:p-[4px] flex justify-end">
                    <button @click="check" :disabled="selected === null"
                        class="w-full md:w-48 bg-turquesa-deep hover:bg-turquesa-deeper disabled:bg-line disabled:text-stone-500 text-white py-4 md:py-3 rounded-lg text-lg font-medium">
                        {{ $t('WelcomeLessonView.verificar') }}
                    </button>
                </div>
            </div>

            <FeedbackModal :show="checked" :title="correct ? $t('WelcomeLessonView.muyBien') : $t('WelcomeLessonView.casi')"
                :message="current.explanation || (correct ? $t('WelcomeLessonView.respuestaCorrecta') : $t('WelcomeLessonView.laRespuestaEra0', [current.options[current.correctAnswer]]))"
                :is-correct="correct" :report-context="reportContext" @continue="next" />
        </div>

        <!-- Racha del día (la misma pantalla que al terminar una lección) -->
        <div v-else-if="stage === 'streak'" class="flex-1 flex items-center justify-center px-4 pt-6 pb-32">
            <StreakCelebration class="w-full max-w-lg" :result="streak" @continue="stage = 'end'" />
        </div>

        <!-- Final -->
        <div v-else class="flex-1 flex items-center justify-center px-4 py-6">
            <div class="max-w-md w-full text-center space-y-4">
                <img :src="tochEnd" :alt="$t('WelcomeLessonView.tochCelebra')" class="mx-auto h-[26dvh] max-h-56 object-contain">
                <h1 class="text-3xl font-bold font-display">{{ $t('WelcomeLessonView.yaDisteTusPrimerosPasos') }}</h1>
                <p v-if="exercises.length" class="text-gray-300 text-lg">
                    {{ $t('WelcomeLessonView.acertaste') }} <strong class="text-turquesa">{{ $t('WelcomeLessonView.n0De1', [score, exercises.length]) }}</strong>.
                </p>
                <p class="text-gray-400">
                    {{ $t(endMessage) }}
                </p>
                <button @click="startCourse"
                    class="w-full bg-turquesa-deep hover:bg-turquesa-deeper text-white py-4 rounded-lg text-lg font-semibold">
                    {{ $t('WelcomeLessonView.empezarElCurso') }}
                </button>
                <button @click="finish('/app')" class="w-full text-gray-400 hover:text-white py-2 font-semibold">
                    {{ $t('WelcomeLessonView.irAlInicio') }}
                </button>
            </div>
        </div>
    </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import { loadWelcome, markWelcomeDone } from '../../data/learning/welcome.js'
import ExerciseImage from '../../components/lesson/ExerciseImage.vue'
import ProcessedText from '../../components/lesson/ProcessedText.vue'
import WordHint from '../../components/lesson/WordHint.vue'
import { resetWordHint } from '../../data/learning/wordHint.js'
import FeedbackModal from '../../components/lesson/FeedbackModal.vue'
import { exerciseReport } from '../../data/app/report.js'
import { splitNote } from '../../data/learning/lessonPlan.js'
import { answerOf } from '../../data/learning/promptHints.js'
import { toch, TOCH_BIENVENIDA, TOCH_FINAL } from '../../data/app/toch.js'
import { t as tr } from '../../i18n/index.js'
import { progressApi } from '../../api/apiClient.js'
import StreakCelebration from '../../components/streak/StreakCelebration.vue'
import { streakSnapshot, projectStreak, markStudiedToday } from '../../data/learning/streak.js'
import { invalidateStats } from '../../data/learning/stats.js'
import { streakScreenOn } from '../../data/account/uiPrefs.js'

// Cada pregunta con un personaje al azar
const CHARACTERS = ['citlali', 'coltzin', 'neza', 'tonatiuh', 'xochitl', 'aquetzalli', 'yohualli']
const tochIntro = toch(TOCH_BIENVENIDA)   // Toch con megáfono
const tochEnd = toch(TOCH_FINAL)          // Toch celebrando
// Mensaje final según los aciertos: 3/4 o más → «¡Lo hiciste muy bien!»; menos → «Ya estás listo…»
const endMessage = computed(() => exercises.value.length && score.value / exercises.value.length >= 0.75
    ? 'WelcomeLessonView.estoApenasEmpieza'
    : 'WelcomeLessonView.yaEstasListo')
const randomCharacter = () => CHARACTERS[Math.floor(Math.random() * CHARACTERS.length)]

const router = useRouter()
const authStore = useAuthStore()

const stage = ref('loading')   // loading | intro | quiz | streak | end
const streak = ref(null)       // { before, after, lit, offline } para StreakCelebration
const exercises = ref([])
const vocabulary = ref([])
const level = ref(null)
const index = ref(0)
const selected = ref(null)
const checked = ref(false)
const finished = ref(false)   // ya se contestó la última pregunta: sin barra de avance
const wordHintVisible = ref(false)   // mensaje «Toca las palabras subrayadas…» (lo decide ProcessedText)
const correct = ref(false)
const score = ref(0)

const langName = computed(() => authStore.selectedLangObj?.langName || tr('js.WelcomeLessonView.tuNuevoIdioma'))
const current = computed(() => exercises.value[index.value] || {})
const done = computed(() => stage.value === 'end' ? exercises.value.length : index.value + (checked.value ? 1 : 0))
// Globo: la aclaración entre paréntesis va en letra chica debajo (splitNote)
const bubble = computed(() => current.value?.note
    ? { text: current.value.answer, note: current.value.note }
    : splitNote(current.value?.answer))
const reportContext = computed(() => checked.value ? exerciseReport(current.value, { selected: selected.value }) : null)
const progress = computed(() => exercises.value.length ? Math.round(done.value / exercises.value.length * 100) : 0)

// Estado visual de una opción (estilos .tl-choice en src/style.css)
function optionClass(i) {
    if (checked.value) {
        if (i === current.value.correctAnswer) return 'is-correct'
        if (i === selected.value) return 'is-wrong'
        return 'opacity-60'
    }
    return selected.value === i ? 'is-selected' : ''
}

function check() {
    if (selected.value === null || checked.value) return
    correct.value = selected.value === current.value.correctAnswer
    if (correct.value) score.value++
    checked.value = true
}

async function next() {
    checked.value = false
    selected.value = null
    if (index.value + 1 >= exercises.value.length) {
        finished.value = true
        markWelcomeDone()
        stage.value = 'loading'
        streak.value = await recordStreak()
        stage.value = streak.value?.lit && streakScreenOn.value ? 'streak' : 'end'
    } else {
        index.value++
    }
}

// La bienvenida terminada cuenta para la racha del día, igual que una lección (lessonApi.js): relee el usuario,
// marca hoy como estudiado y limpia la caché de estadísticas. Sin conexión o con error devuelve null y no bloquea nada.
async function recordStreak() {
    const userId = authStore.user?.id
    const languageId = authStore.selectedLangId
    if (!userId || !languageId) return null
    const before = streakSnapshot(authStore.user)
    try {
        await progressApi.welcome(userId, languageId)
    } catch {
        return null   // la racha se cuenta con la siguiente lección
    }
    try { await authStore.refreshUser() } catch { /* se calcula abajo */ }
    const after = authStore.user?.studiedToday ? streakSnapshot(authStore.user) : projectStreak(before)
    markStudiedToday()
    invalidateStats(languageId)
    return { before, after, lit: !before.today, offline: false }
}

function finish(path) {
    markWelcomeDone()
    router.replace(path)
}

const startCourse = () => finish(level.value ? `/app/nivel/${level.value.id}` : '/app')

onMounted(async () => {
    resetWordHint()
    try {
        const data = await loadWelcome()
        level.value = data.level
        exercises.value = data.exercises.map(e => ({ ...e, character: randomCharacter() }))
        vocabulary.value = Array.isArray(data.vocabulary) ? data.vocabulary
            : Object.entries(data.vocabulary || {}).map(([word, v]) => ({ word, ...v }))
    } catch (e) {
        console.warn('[bienvenida] no se pudo cargar:', e)
    }
    // Sin ejercicios no hay nada que mostrar: directo al curso
    if (!exercises.value.length) return finish('/app')
    stage.value = 'intro'
})
</script>
