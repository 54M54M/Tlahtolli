<template>
    <!-- Memorama (Centro de práctica): voltear dos cartas y unir cada palabra con su traducción.
         Palabras de las lecciones ya terminadas; no gasta energía ni da premio. -->
    <!-- La portada usa el ancho normal de la app; el juego/ejercicios, el de las lecciones -->
    <div class="text-white flex flex-col" :class="step === 'intro' ? '' : 'pt-[10%] -mx-2 md:mx-[-50%] md:pt-[12%]'">
        <Header v-if="step === 'play'" variant="lesson" :title="$t('PracticeView.memorama')" :subtitle="$t('QuickReviewView.gratisNoGastaEnergia')"
            :progress-current="found.size" :progress-total="pairCount" back-route="/app/practica" @exit-lesson="exitOpen = true" />

        <div v-if="step === 'loading'" class="flex items-center justify-center h-64">
            <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-white"></div>
        </div>

        <!-- Portada: palabras que ya se vieron en las lecciones -->
        <PracticeIntro v-else-if="step === 'intro'" :title="$t('MemoryGameView.practicaLasPalabrasQueYa')"
            :count-label="$t('MemoryGameView.palabras0', [known.length])" :words="known" @start="start">
            <template #icon><Layers class="w-8 h-8" /></template>
        </PracticeIntro>

        <!-- Aún no hay palabras vistas -->
        <Card v-else-if="step === 'empty'" class="text-center max-w-md mx-auto mt-10">
            <img :src="tochImg" :alt="$t('QuickReviewView.toch')" class="mx-auto mb-4 h-40 object-contain" />
            <h2 class="text-xl font-bold mb-2">{{ $t('QuickReviewView.todaviaNoHayQueRepasar') }}</h2>
            <p class="text-gray-300 text-sm mb-6">{{ emptyMsg }}</p>
            <div class="md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0 md:border-t md:border-gray-700">
                <div class="md:max-w-2xl md:mx-auto md:p-[4px]">
                    <button type="button" class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg w-full uppercase"
                        @click="leave">{{ $t('QuickReviewView.volver') }}</button>
                </div>
            </div>
        </Card>

        <!-- Tablero -->
        <div v-else-if="step === 'play'" class="flex-1 flex justify-center items-center md:mt-[9%]">
            <div class="flex flex-col w-full items-center">
                <h1 class="hidden md:block w-full text-3xl ml-20 font-bold mb-4">{{ $t('MemoryGameView.encuentraLosPares') }}</h1>
                <div class="w-full max-w-2xl">
                    <Card>
                        <h2 class="md:hidden block mb-4 text-xl font-semibold">{{ $t('MemoryGameView.encuentraLosPares') }}</h2>
                        <div class="grid grid-cols-3 md:grid-cols-4 gap-3" translate="no">
                            <button v-for="c in deck" :key="c.id" type="button" class="tl-flip h-[84px] md:h-[92px]"
                                :class="{ 'is-up': isUp(c) }" :disabled="isUp(c) || busy"
                                :aria-label="isUp(c) ? c.text : $t('MemoryGameView.cartaBocaAbajo')" @click="flip(c)">
                                <span class="tl-flip-in">
                                    <span class="tl-flip-face tl-flip-back rounded-lg bg-turquesa-deep border-2 border-turquesa-deeper flex items-center justify-center">
                                        <Layers class="w-7 h-7 text-white/60" aria-hidden="true" />
                                    </span>
                                    <span class="tl-flip-face tl-flip-front tl-choice p-2 flex items-center justify-center text-center break-words"
                                        :class="faceState(c)">
                                        <span class="text-sm md:text-base">{{ c.text }}</span>
                                    </span>
                                </span>
                            </button>
                        </div>
                    </Card>
                </div>
            </div>
        </div>

        <!-- Final -->
        <Card v-else-if="step === 'done'" class="text-center max-w-md mx-auto mt-6">
            <img :src="tochImg" :alt="$t('QuickReviewView.toch')" class="mx-auto mb-4 h-40 object-contain" />
            <h2 class="text-xl font-bold">{{ $t('MemoryGameView.memoramaCompleto') }}</h2>
            <p class="text-gray-300 text-sm mt-2 mb-6">{{ $t('MemoryGameView.lo0ParesEn1Intentos', [pairCount, tries]) }}</p>
            <div class="md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0 md:border-t md:border-gray-700">
                <div class="grid gap-3 md:grid-cols-2 md:max-w-2xl md:mx-auto md:p-[4px]">  <!-- escritorio: secundario a la izquierda, principal a la derecha -->
                    <button type="button" data-tl-sound="tap" @click="start"
                        class="md:order-2 bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg w-full uppercase">
                        {{ $t('MemoryGameView.jugarOtraVez') }}
                    </button>
                    <button type="button" data-tl-sound="tap" @click="leave"
                        class="bg-gray-700 hover:bg-gray-600 text-white font-extrabold py-3 px-6 rounded-lg w-full uppercase">
                        {{ $t('QuickReviewView.continuar') }}
                    </button>
                </div>
            </div>
        </Card>

        <ExitConfirmModal :show="exitOpen" :title="$t('MemoryGameView.salirDelMemorama')" :message="$t('MemoryGameView.siSalesAhoraSePierde')"
            :stay-label="$t('MemoryGameView.seguirJugando')" @close="exitOpen = false" @confirm="leave" />
    </div>
</template>

<script setup>
import { onMounted, ref, onUnmounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { Layers } from 'lucide-vue-next'
import Header from '../../components/layout/vHeader.vue'
import Card from '../../components/ui/Card.vue'
import ExitConfirmModal from '../../components/lesson/ExitConfirmModal.vue'
import PracticeIntro from '../../components/practice/PracticeIntro.vue'
import { lessonMode } from '../../data/app/layoutMode.js'
import { buildMemoryDeck, MEMORY_MIN_PAIRS } from '../../data/learning/memory.js'
import { vocabList } from '../../data/learning/lessonPlan.js'
import { loadSeenVocabulary } from '../../data/tianquiz/quickReview.js'
import { leaveTo } from '../../router/leave.js'
import { tochRandom } from '../../data/app/toch.js'
import { feedback } from '../../data/app/feedback.js'
import { t as tr } from '../../i18n/index.js'

const FLIP_BACK_MS = 900

const router = useRouter()
const step = ref('loading')       // loading · empty · intro · play · done
// Portada con menús; juego/ejercicios en pantalla completa como las lecciones
watch(step, (v) => { lessonMode.value = v === 'play' || v === 'done' })
onUnmounted(() => { lessonMode.value = false })
const known = ref([])             // palabras vistas (portada)
const deck = ref([])
const pairCount = ref(0)
const open = ref([])              // cartas volteadas del intento actual (máximo 2)
const found = ref(new Set())      // pares encontrados
const wrong = ref(false)
const busy = ref(false)
const tries = ref(0)
const exitOpen = ref(false)
const emptyMsg = ref(tr('js.QuickReviewView.terminaTuPrimeraLeccionY'))
const tochImg = tochRandom()
let seen = []

onMounted(async () => {
    try {
        seen = await loadSeenVocabulary()
    } catch (e) {
        if (e?.offline) emptyMsg.value = tr('js.MemoryGameView.sinConexion')
    }
    known.value = vocabList(seen).map((v) => ({ word: v.word, translation: v.translation }))
    step.value = buildMemoryDeck(seen).length >= MEMORY_MIN_PAIRS * 2 ? 'intro' : 'empty'
})

function start() {
    deck.value = buildMemoryDeck(seen)
    pairCount.value = deck.value.length / 2
    open.value = []
    found.value = new Set()
    wrong.value = false
    busy.value = false
    tries.value = 0
    step.value = deck.value.length ? 'play' : 'empty'
}

function isUp(c) {
    return found.value.has(c.pair) || open.value.some((o) => o.id === c.id)
}

function faceState(c) {
    if (found.value.has(c.pair)) return 'is-correct'
    if (wrong.value && open.value.some((o) => o.id === c.id)) return 'is-wrong'
    return 'is-selected'
}

function flip(c) {
    if (busy.value || isUp(c)) return
    open.value = [...open.value, c]
    if (open.value.length < 2) { feedback('tap'); return }
    tries.value++
    const [a, b] = open.value
    if (a.pair === b.pair) {
        found.value = new Set([...found.value, a.pair])
        open.value = []
        feedback('pair')
        if (found.value.size === pairCount.value) {
            busy.value = true
            setTimeout(() => { feedback('complete'); step.value = 'done' }, 600)
        }
        return
    }
    wrong.value = true
    busy.value = true
    feedback('miss')
    setTimeout(() => { open.value = []; wrong.value = false; busy.value = false }, FLIP_BACK_MS)
}

function leave() {
    exitOpen.value = false
    leaveTo(router, '/app/practica')
}
</script>

<style scoped>
/* Carta que se voltea: atrás (boca abajo) y frente con el estilo de las opciones de los ejercicios (.tl-choice) */
.tl-flip { perspective: 800px; background: transparent; padding: 0; border: 0; }
.tl-flip-in { position: relative; display: block; width: 100%; height: 100%; transition: transform .35s ease; transform-style: preserve-3d; }
.tl-flip.is-up .tl-flip-in { transform: rotateY(180deg); }
.tl-flip-face { position: absolute; inset: 0; backface-visibility: hidden; -webkit-backface-visibility: hidden; }
.tl-flip-front { transform: rotateY(180deg); }
@media (prefers-reduced-motion: reduce) { .tl-flip-in { transition: none; } }
</style>
