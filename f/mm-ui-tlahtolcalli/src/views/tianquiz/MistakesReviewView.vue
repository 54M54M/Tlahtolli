<template>
    <!-- Repaso de errores (Tianquiz): las palabras que más falla el usuario (ta_word_mistakes). No gasta energía;
         al terminar da tomīn una vez al día y lo acertado baja en la lista. -->
    <!-- La portada usa el ancho normal de la app; el juego/ejercicios, el de las lecciones -->
    <div class="text-white flex flex-col" :class="step === 'intro' ? '' : 'pt-[10%] -mx-2 md:mx-[-50%] md:pt-[12%]'">
        <Header v-if="step === 'play'" variant="lesson" :title="$t('MistakesReviewView.repasoDeErrores')" :subtitle="$t('QuickReviewView.gratisNoGastaEnergia')"
            :progress-current="index" :progress-total="exercises.length" back-route="/app" @exit-lesson="exitOpen = true" />

        <div v-if="step === 'loading'" class="flex items-center justify-center h-64">
            <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-white"></div>
        </div>

        <!-- Portada: las palabras que más falla (primero las de más errores) -->
        <PracticeIntro v-else-if="step === 'intro'" :title="$t('MistakesReviewView.repasaTusErrores')"
            :count-label="$t('MistakesReviewView.errores0', [failed.length])" :words="failed" box-class="bg-error/15 text-error"
            :back-route="backTo" @start="step = 'play'">
            <template #icon><span class="text-3xl font-extrabold">↻</span></template>
        </PracticeIntro>

        <!-- Aún no hay palabras vistas -->
        <Card v-else-if="step === 'empty'" class="text-center max-w-md mx-auto mt-10">
            <img :src="tochImg" :alt="$t('QuickReviewView.toch')" class="mx-auto mb-4 h-40 object-contain" />
            <h2 class="text-xl font-bold mb-2">{{ $t('MistakesReviewView.sinErrores') }}</h2>
            <p class="text-gray-300 text-sm mb-6">{{ emptyMsg }}</p>
            <!-- En escritorio la barra va entre el menú (md:left-60) y el panel (lg:right-96), centrada con la columna -->
            <div class="md:fixed md:bottom-0 md:left-60 md:right-0 lg:right-96 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0">
                <div class="md:max-w-2xl md:mx-auto md:p-[4px]">
                    <button type="button" class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg w-full uppercase"
                        @click="leave">{{ $t('QuickReviewView.volver') }}</button>
                </div>
            </div>
        </Card>

        <!-- Ejercicio (mismo diseño que LessonView) -->
        <ReviewExercise v-else-if="step === 'play'" :exercise="current" :index="index" kind="mistake"
            :selected="selected" :show-result="showResult" :is-correct="isCorrect" :show-feedback="showFeedback"
            :feedback-title="fbTitle" :feedback-message="fbMessage"
            @select="selected = $event" @verify="verify" @continue="next" @match-done="onMatchDone" />

        <!-- Final: tomīn (una vez al día) y cuántas quedan por repasar -->
        <Card v-else-if="step === 'done'" class="text-center max-w-md mx-auto mt-6">
            <div class="relative w-40 h-40 mx-auto flex items-center justify-center">
                <span class="absolute inset-6 rounded-full blur-2xl bg-barro/40"></span>
                <TominIcon :size="96" class="relative" />
            </div>
            <template v-if="rewardError">
                <h2 class="text-xl font-bold mt-2">{{ $t('QuickReviewView.buenRepaso') }}</h2>
                <p class="text-gray-300 text-sm mt-2 mb-6">{{ rewardError }}</p>
            </template>
            <template v-else>
                <p v-if="gained > 0" class="text-6xl font-extrabold font-display leading-none text-barro">+{{ gained }}</p>
                <p v-if="gained > 0" class="text-lg font-bold text-barro">tomīn</p>
                <h2 v-else class="text-xl font-bold mt-2">{{ $t('QuickReviewView.buenRepaso') }}</h2>
                <p class="text-gray-300 text-sm mt-2">{{ $t('MistakesReviewView.acertaste0De1', [correct, exercises.length]) }}</p>
                <p class="text-gray-400 text-xs mt-1 mb-6">{{ left > 0 ? $t('MistakesReviewView.quedan0', [left]) : $t('MistakesReviewView.yaNoQuedan') }}</p>
            </template>
            <div class="md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0">
                <div class="md:max-w-2xl md:mx-auto md:p-[4px]">
                    <button type="button" data-tl-sound="tap" @click="leave"
                        class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg w-full uppercase">
                        {{ $t('QuickReviewView.continuar') }}
                    </button>
                </div>
            </div>
        </Card>

        <ExitConfirmModal :show="exitOpen" :title="$t('ExitConfirmModal.salirDelRepaso')" :message="$t('ExitConfirmModal.siSalesAhoraPerderasRepaso')"
            :stay-label="$t('ExitConfirmModal.continuarRepaso')" @close="exitOpen = false" @confirm="leave" />
    </div>
</template>

<script setup>
import { computed, onMounted, ref, onUnmounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import Header from '../../components/layout/vHeader.vue'
import Card from '../../components/ui/Card.vue'
import ReviewExercise from '../../components/lesson/ReviewExercise.vue'
import PracticeIntro from '../../components/practice/PracticeIntro.vue'
import { lessonMode } from '../../data/app/layoutMode.js'
import ExitConfirmModal from '../../components/lesson/ExitConfirmModal.vue'
import TominIcon from '../../components/tianquiz/TominIcon.vue'
import { buildMistakesReview, normalize, vocabList } from '../../data/learning/lessonPlan.js'
import { loadSeenVocabulary } from '../../data/tianquiz/quickReview.js'
import { mistakesApi } from '../../api/apiClient.js'
import { mistakeLog } from '../../data/learning/mistakes.js'
import { leaveTo } from '../../router/leave.js'
import { tochRandom } from '../../data/app/toch.js'
import { motivationOn } from '../../data/account/uiPrefs.js'
import { feedback } from '../../data/app/feedback.js'
import { t as tr } from '../../i18n/index.js'

const router = useRouter()
const route = useRoute()
const step = ref('loading')       // loading · empty · intro · play · done
// Portada con menús; juego/ejercicios en pantalla completa como las lecciones
watch(step, (v) => { lessonMode.value = v === 'play' || v === 'done' })
onUnmounted(() => { lessonMode.value = false })
const failed = ref([])            // palabras falladas (portada)
const exercises = ref([])
const index = ref(0)
const selected = ref(null)
const showResult = ref(false)
const isCorrect = ref(false)
const showFeedback = ref(false)
const fbTitle = ref('')
const fbMessage = ref('')
const correct = ref(0)
const gained = ref(0)
const rewardError = ref('')
const left = ref(0)
const log = mistakeLog()
const emptyMsg = ref(tr('js.MistakesReviewView.cuandoFallesUnaPalabra'))
const tochImg = tochRandom()

const current = computed(() => exercises.value[index.value] || {})
const exitOpen = ref(false)

onMounted(async () => {
    try {
        const list = (await mistakesApi.list()) || []
        if (list.length) {
            const seen = await loadSeenVocabulary(100)
            const wanted = new Set(list.map((m) => normalize(m.word)))
            const focus = seen.filter((v) => wanted.has(normalize(v.word)))
            exercises.value = buildMistakesReview({ focus, seen, count: 6 })
            // Mismo orden que la lista del back (más errores primero)
            const byWord = new Map(vocabList(focus).map((v) => [normalize(v.word), v]))
            failed.value = list.map((m) => byWord.get(normalize(m.word))).filter(Boolean)
                .map((v) => ({ word: v.word, translation: v.translation }))
        }
    } catch (e) {
        if (e?.offline) emptyMsg.value = tr('js.MistakesReviewView.sinConexion')
    }
    step.value = exercises.value.length >= 2 ? 'intro' : 'empty'
})


function verify() {
    if (showResult.value || selected.value === null) return
    showResult.value = true
    isCorrect.value = selected.value === current.value.correctAnswer
    log.note(current.value.vocabWord, isCorrect.value)
    if (isCorrect.value) correct.value++
    fbTitle.value = isCorrect.value ? tr('js.QuickReviewView.buenTrabajo') : tr('js.QuickReviewView.casi')
    fbMessage.value = current.value.explanation || ''
    showFeedback.value = true
}

function onMatchDone(mistakes) {
    isCorrect.value = mistakes === 0
    if (isCorrect.value) correct.value++
    fbTitle.value = isCorrect.value ? tr('js.QuickReviewView.queBuenOjo') : tr('js.QuickReviewView.loLograste')
    fbMessage.value = !isCorrect.value && motivationOn.value ? tr('js.QuickReviewView.equivocarseTambienEsParteDe') : ''
    showFeedback.value = true
}

async function next() {
    showFeedback.value = false
    showResult.value = false
    selected.value = null
    if (index.value + 1 < exercises.value.length) {
        index.value++
        return
    }
    index.value = exercises.value.length
    try {
        const res = await mistakesApi.finish(log.misses, log.hits)
        gained.value = res?.earned ?? 0
        left.value = res?.left ?? 0
        feedback('complete')
    } catch (e) {
        rewardError.value = e?.offline ? tr('js.MistakesReviewView.sinConexionAlTerminar') : (e?.message || tr('js.MistakesReviewView.noSeGuardo'))
    }
    step.value = 'done'
}

// Se vuelve a donde se entró: Centro de práctica (?desde=practica) o Tianquiz
const backTo = route.query.desde === 'practica' ? '/app/practica' : '/app/tianquiz'

function leave() {
    leaveTo(router, backTo)
}
</script>
