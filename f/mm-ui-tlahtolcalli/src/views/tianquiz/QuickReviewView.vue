<template>
    <!-- Repaso rápido (Tianquiz / hoja de energía): unos ejercicios con palabras ya vistas. No gasta energía;
         al terminar el servidor regala energía (hasta 3 veces al día). -->
    <div class="text-white pt-[10%] flex flex-col -mx-2 md:mx-[-50%] md:pt-[12%]">
        <Header v-if="step === 'play'" variant="lesson" :title="$t('QuickReviewView.repasoRapido')" :subtitle="$t('QuickReviewView.gratisNoGastaEnergia')"
            :progress-current="index" :progress-total="exercises.length" back-route="/app" />

        <div v-if="step === 'loading'" class="flex items-center justify-center h-64">
            <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-white"></div>
        </div>

        <!-- Aún no hay palabras vistas -->
        <Card v-else-if="step === 'empty'" class="text-center max-w-md mx-auto mt-10">
            <img :src="tochImg" :alt="$t('QuickReviewView.toch')" class="mx-auto mb-4 h-40 object-contain" />
            <h2 class="text-xl font-bold mb-2">{{ $t('QuickReviewView.todaviaNoHayQueRepasar') }}</h2>
            <p class="text-gray-300 text-sm mb-6">{{ emptyMsg }}</p>
            <button type="button" class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg w-full uppercase"
                @click="leave">{{ $t('QuickReviewView.volver') }}</button>
        </Card>

        <!-- Ejercicio -->
        <div v-else-if="step === 'play'" class="flex-1 flex items-center justify-center md:mt-[4%]">
            <div class="w-full max-w-2xl">
                <Card>
                    <p class="text-xs font-bold tracking-widest uppercase mb-1 flex items-center gap-1 text-turquesa">
                        <span aria-hidden="true">↻</span>{{ $t('QuickReviewView.repaso') }}
                    </p>
                    <h2 class="text-xl font-semibold mb-4">{{ current.question }}</h2>

                    <div v-if="current.type === 'match'" class="mt-4">
                        <MatchPairs :key="`qr-${index}`" :pairs="current.pairs" :left="current.left" :right="current.right"
                            @done="onMatchDone" />
                    </div>

                    <template v-else>
                        <div class="flex items-center gap-3 mb-4">
                            <ExerciseImage :characterName="current.character" :imageState="!showResult || isCorrect"
                                :showAnswer="!!current.answer" :altText="$t('QuickReviewView.personaje0', [current.character])" />
                            <div v-if="current.answer" class="relative flex-1 min-w-0">
                                <div class="relative text-white bg-surface-0 border border-line py-3 px-4 text-center rounded-lg shadow-lg inline-block max-w-full break-words">
                                    <p class="text-lg font-medium">{{ current.answer }}</p>
                                    <span v-if="current.note" class="block mt-1 text-xs font-normal text-gray-400">{{ current.note }}</span>
                                </div>
                            </div>
                        </div>
                        <div class="grid grid-cols-2 gap-3">
                            <button v-for="(option, i) in current.options" :key="i" type="button" :disabled="showResult"
                                :class="choiceState(i)" @click="selected = i"
                                class="tl-choice h-[65px] md:h-[58px] p-3 tracking-wider flex items-center justify-center text-center break-words w-full">
                                <span class="text-sm md:text-base">{{ option }}</span>
                            </button>
                        </div>
                        <div class="tl-kb fixed bottom-0 left-0 right-0 p-5 max-w-2xl mx-auto" :class="{ hidden: showFeedback }">
                            <button type="button" :disabled="selected === null" @click="verify"
                                class="w-full bg-turquesa-deep hover:bg-turquesa-deeper text-white py-5 md:py-3 px-8 rounded-lg disabled:bg-line disabled:text-stone-500 text-lg font-medium">
                                {{ $t('QuickReviewView.verificar') }}
                            </button>
                        </div>
                    </template>

                    <FeedbackModal :show="showFeedback" :title="fbTitle" :message="fbMessage" :is-correct="isCorrect"
                        @continue="next" />
                </Card>
            </div>
        </div>

        <!-- Final: energía regalada -->
        <Card v-else-if="step === 'done'" class="text-center max-w-md mx-auto mt-6">
            <div class="relative w-40 h-40 mx-auto flex items-center justify-center">
                <span class="absolute inset-6 rounded-full blur-2xl bg-cempasuchil/40"></span>
                <BoltIcon :size="96" class="relative" />
            </div>
            <template v-if="rewardError">
                <h2 class="text-xl font-bold mt-2">{{ $t('QuickReviewView.buenRepaso') }}</h2>
                <p class="text-gray-300 text-sm mt-2 mb-6">{{ rewardError }}</p>
            </template>
            <template v-else>
                <p class="text-6xl font-extrabold font-display leading-none text-cempasuchil">+{{ gained }}</p>
                <p class="text-lg font-bold text-cempasuchil">{{ $t('QuickReviewView.deEnergia') }}</p>
                <p class="text-gray-300 text-sm mt-2 mb-6">{{ $t('QuickReviewView.acertaste0De1A', [correct, exercises.length]) }}</p>
            </template>
            <button type="button" data-tl-sound="tap" @click="leave"
                class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg w-full uppercase">
                {{ $t('QuickReviewView.continuar') }}
            </button>
        </Card>
    </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import Header from '../../components/layout/vHeader.vue'
import Card from '../../components/ui/Card.vue'
import FeedbackModal from '../../components/lesson/FeedbackModal.vue'
import MatchPairs from '../../components/lesson/MatchPairs.vue'
import ExerciseImage from '../../components/lesson/ExerciseImage.vue'
import BoltIcon from '../../components/tianquiz/BoltIcon.vue'
import { buildQuickReview } from '../../data/learning/lessonPlan.js'
import { loadSeenVocabulary } from '../../data/tianquiz/quickReview.js'
import { finishQuickReview, tianquiz } from '../../data/tianquiz/tianquiz.js'
import { leaveTo } from '../../router/leave.js'
import { tochRandom } from '../../data/app/toch.js'
import { motivationOn } from '../../data/account/uiPrefs.js'
import { feedback } from '../../data/app/feedback.js'
import { t as tr } from '../../i18n/index.js'

const router = useRouter()
const step = ref('loading')       // loading · empty · play · done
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
const emptyMsg = ref(tr('js.QuickReviewView.terminaTuPrimeraLeccionY'))
const tochImg = tochRandom()

const current = computed(() => exercises.value[index.value] || {})

onMounted(async () => {
    try {
        const seen = await loadSeenVocabulary()
        exercises.value = buildQuickReview({ seen, count: 4 })
    } catch (e) {
        if (e?.offline) emptyMsg.value = tr('js.QuickReviewView.sinConexionElRepasoRapido')
    }
    step.value = exercises.value.length >= 2 ? 'play' : 'empty'
})

function choiceState(i) {
    if (showResult.value && i === current.value.correctAnswer) return 'is-correct'
    if (showResult.value && i === selected.value) return 'is-wrong'
    return selected.value === i ? 'is-selected' : ''
}

function verify() {
    if (showResult.value || selected.value === null) return
    showResult.value = true
    isCorrect.value = selected.value === current.value.correctAnswer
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
        await finishQuickReview()
        gained.value = tianquiz.value?.repasoEnergy ?? 2
        feedback('complete')
    } catch (e) {
        rewardError.value = e?.offline ? tr('js.QuickReviewView.sinConexionEstaVezNo') : (e?.message || tr('js.QuickReviewView.noSePudoSumarLa'))
    }
    step.value = 'done'
}

function leave() {
    leaveTo(router, '/app')
}
</script>
