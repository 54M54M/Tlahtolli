<template>
    <!-- Cursos de la portada: carrusel (3 a la vista en PC, uno con la orilla del siguiente en celular; hasta 5 cursos,
         con más de 5 la última tarjeta es «Ver todos los idiomas») y la hoja
         «Todos los idiomas» con buscador, agrupada por familia. Elegir un curso entra directo a él
         (sin sesión: después de crear la cuenta o iniciar sesión). -->
    <div>
        <div class="flex items-center justify-between mb-4">
            <p class="text-gray-400 text-sm">{{ $t('LandingCourses.cursos', { n: courses.length }, courses.length) }}</p>
            <div v-if="cardCount > perView" class="hidden md:flex gap-2">
                <button type="button" class="w-10 h-10 rounded-full border border-line bg-surface-2 text-xl hover:border-turquesa disabled:opacity-40 disabled:hover:border-line"
                    :disabled="pos === 0" :aria-label="$t('LandingCourses.anteriores')" @click="slide(-1)">‹</button>
                <button type="button" class="w-10 h-10 rounded-full border border-line bg-surface-2 text-xl hover:border-turquesa disabled:opacity-40 disabled:hover:border-line"
                    :disabled="pos >= cardCount - perView" :aria-label="$t('LandingCourses.siguientes')" @click="slide(1)">›</button>
            </div>
        </div>

        <div ref="track" class="courses-track flex gap-6 overflow-x-auto pb-2 mb-4"
            :class="[dragging ? 'cursor-grabbing select-none' : 'snap-x snap-mandatory scroll-smooth', cardCount > 1 ? 'cursor-grab' : '']"
            :style="{ '--per': perView }" @scroll.passive="onScroll"
            @pointerdown="dragStart" @pointermove="dragMove" @pointerup="dragEnd" @pointercancel="dragEnd"
            @dragstart.prevent>
            <article v-for="c in shown" :key="c.code"
                class="course-card snap-start shrink-0 bg-surface-2 border border-line rounded-xl p-7 flex flex-col"
                :class="{ 'is-single': cardCount === 1 }">
                <div class="flex items-center justify-between gap-3 mb-4">
                    <h3 class="text-2xl font-bold">{{ c.name }}</h3>
                    <span class="text-xs font-semibold px-2.5 py-1 rounded-full whitespace-nowrap"
                        :style="{ color: languageColor(c), backgroundColor: languageColor(c, 0.15) }">{{ $t('LandingView.cursoEnDesarrollo') }}</span>
                </div>
                <p class="text-gray-400 mb-6 flex-1">{{ c.description }}</p>
                <p v-if="c.familyName" class="text-xs text-gray-500 mb-1">{{ c.familyName }}</p>
                <dl class="grid grid-cols-4 gap-2 text-center tabular-nums">
                    <div v-for="s in stats(c)" :key="s[0]">
                        <dt class="text-[10px] sm:text-xs text-gray-400 uppercase tracking-wider">{{ s[0] }}</dt>
                        <dd class="text-2xl font-bold font-display">{{ s[1] }}</dd>
                    </div>
                </dl>
            </article>
            <!-- Más de 5 cursos: la sexta tarjeta abre «Todos los idiomas» (y ya no se muestra el enlace de abajo) -->
            <button v-if="hidden > 0" type="button"
                class="course-card snap-start shrink-0 bg-surface-2 border border-line rounded-xl p-7 flex flex-col items-center justify-center text-center hover:border-turquesa"
                @click="!wasDrag() && (open = true)">
                <span class="text-5xl font-bold font-display text-turquesa mb-2">+{{ hidden }}</span>
                <span class="text-gray-400 mb-6">{{ $t('LandingCourses.masIdiomas', { n: hidden }, hidden) }}</span>
                <span class="text-turquesa font-semibold">{{ $t('LandingCourses.verTodos') }} ›</span>
            </button>
        </div>

        <div class="flex items-center justify-between md:justify-center gap-4">
            <p v-if="cardCount > 1" class="md:hidden text-sm text-gray-400 tabular-nums">{{ $t('LandingCourses.contador', [pos + 1, cardCount]) }}</p>
            <button v-if="!hidden" type="button" class="text-turquesa font-semibold hover:underline" @click="open = true">{{ $t('LandingCourses.verTodos') }} ›</button>
        </div>

        <!-- Todos los idiomas: hoja pegada abajo en celular, modal centrado en PC -->
        <Teleport to="body">
            <div v-if="open" class="fixed inset-0 z-[60] bg-black/60 flex items-end md:items-center justify-center"
                @click.self="open = false" @keydown.esc="open = false">
                <div ref="sheet" tabindex="-1" class="bg-surface-1 text-white w-full md:max-w-lg rounded-t-2xl md:rounded-2xl p-5 max-h-[80vh] flex flex-col outline-none"
                    role="dialog" aria-modal="true" :aria-label="$t('LandingView.idiomasDisponibles')">
                    <div class="flex items-center justify-between mb-3">
                        <h3 class="text-lg font-semibold">{{ $t('LandingView.idiomasDisponibles') }}</h3>
                        <button type="button" class="text-gray-400 hover:text-white text-xl leading-none px-1" :aria-label="$t('LetterSheet.cerrar')" @click="open = false">✕</button>
                    </div>
                    <input v-model="query" type="search" :placeholder="$t('LandingCourses.buscar')" :aria-label="$t('LandingCourses.buscar')"
                        class="w-full bg-surface-2 border border-line rounded-lg px-3 py-2 mb-3 text-sm focus:outline-none focus:border-turquesa">
                    <div class="overflow-y-auto space-y-4 -mx-1 px-1">
                        <section v-for="g in groups" :key="g.family">
                            <p class="text-xs text-gray-400 uppercase tracking-wider mb-1">{{ g.name }}</p>
                            <button v-for="c in g.items" :key="c.code" type="button"
                                class="w-full flex items-center gap-3 p-3 rounded-lg hover:bg-gray-700 text-left" @click="start(c.code)">
                                <span class="flex-1 min-w-0">
                                    <span class="font-semibold block">{{ c.name }}</span>
                                    <span class="text-xs text-gray-400">{{ detail(c) }}</span>
                                </span>
                                <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
                            </button>
                        </section>
                        <p v-if="!groups.length" class="text-center text-gray-400 py-6">{{ $t('LandingCourses.sinResultados') }}</p>
                    </div>
                </div>
            </div>
        </Teleport>
    </div>
</template>

<script setup>
import { ref, computed, watch, nextTick, onMounted, onBeforeUnmount } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import { t as tr } from '../../i18n/index.js'
import { languageColor } from '../../utils/palette.js'
import { fallbackCourses, loadLandingCourses, groupByFamily } from '../../data/app/landingCourses.js'
import { setPendingCourse } from '../../data/app/pendingCourse.js'

const router = useRouter()
const authStore = useAuthStore()

const courses = ref(fallbackCourses())

// Hasta 5 cursos en el carrusel; con más, los primeros 5 + la tarjeta «Ver todos los idiomas»
const MAX_CARDS = 5
const shown = computed(() => courses.value.slice(0, MAX_CARDS))
const hidden = computed(() => Math.max(0, courses.value.length - MAX_CARDS))
const cardCount = computed(() => shown.value.length + (hidden.value > 0 ? 1 : 0))
const perView = computed(() => Math.min(3, Math.max(1, cardCount.value)))

// ── Carrusel ──
const track = ref(null)
const pos = ref(0)
const step = () => (track.value?.firstElementChild?.offsetWidth || 0) + 24   // ancho de la tarjeta + gap-6
function onScroll() {
    const s = step()
    if (s) pos.value = Math.round(track.value.scrollLeft / s)
}
const slide = (d) => track.value?.scrollBy({ left: d * step(), behavior: 'smooth' })

// Arrastrar con el mouse (en celular el dedo ya desliza): sin snap mientras se arrastra; al soltar, a la tarjeta más cercana
const dragging = ref(false)
let drag = null
let lastDragAt = 0
const wasDrag = () => Date.now() - lastDragAt < 300   // al soltar un arrastre sobre la tarjeta no se abre la hoja
function dragStart(e) {
    if (e.pointerType !== 'mouse' || e.button !== 0 || !track.value) return
    drag = { x: e.clientX, left: track.value.scrollLeft, dx: 0, moved: false, id: e.pointerId }
}
function dragMove(e) {
    if (!drag) return
    const dx = e.clientX - drag.x
    if (!drag.moved && Math.abs(dx) < 5) return
    if (!drag.moved) track.value.setPointerCapture?.(drag.id)   // sigue el arrastre aunque el mouse salga del carrusel
    drag.moved = true
    drag.dx = dx
    dragging.value = true
    track.value.scrollLeft = drag.left - dx
}
function dragEnd() {
    if (!drag) return
    const { moved, dx, left } = drag
    drag = null
    if (!moved) return
    lastDragAt = Date.now()
    const el = track.value, s = step()
    dragging.value = false
    if (!el || !s) return
    // con mover un poco (15 % de la tarjeta) ya pasa a la siguiente o a la anterior
    let idx = Math.round(el.scrollLeft / s)
    if (idx === Math.round(left / s) && Math.abs(dx) > s * 0.15) idx += dx < 0 ? 1 : -1
    el.scrollTo({ left: Math.max(0, idx) * s, behavior: 'smooth' })
}

const stats = (c) => [
    [tr('js.LandingView.statNiveles'), c.levels], [tr('js.LandingView.statUnidades'), c.units],
    [tr('js.LandingView.statPalabras'), c.words], [tr('js.LandingView.statEjercicios'), c.exercises],
]
const detail = (c) => [c.code, c.variant, tr('LandingCourses.niveles', { n: c.levels }, c.levels), tr('LandingCourses.palabras', { n: c.words }, c.words)]
    .filter(Boolean).join(' · ')

// ── Todos los idiomas ──
const open = ref(false)
const query = ref('')
const sheet = ref(null)
const groups = computed(() => groupByFamily(courses.value, query.value))

// #app es el que tiene el scroll: se congela mientras la hoja está abierta
function lockScroll(locked) {
    const scroller = typeof document !== 'undefined' ? document.getElementById('app') : null
    if (scroller) scroller.style.overflow = locked ? 'hidden' : ''
}
watch(open, async (v) => {
    lockScroll(v)
    if (v) { await nextTick(); sheet.value?.focus() } else query.value = ''
})
onBeforeUnmount(() => lockScroll(false))

// Con sesión entra directo al curso; sin sesión, después de crear la cuenta o iniciar sesión
function start(code) {
    open.value = false
    setPendingCourse(code)
    if (authStore.user) router.push('/app/idioma')
    else router.push({ path: '/', query: { auth: 'register' } })
}

onMounted(async () => {
    const rows = await loadLandingCourses()
    if (rows) courses.value = rows
})
</script>

<style scoped>
.courses-track { scrollbar-width: none; }
.courses-track::-webkit-scrollbar { display: none; }
.course-card { width: 85%; }
.course-card.is-single { width: 100%; }
@media (min-width: 768px) {
    .course-card { width: calc((100% - (var(--per) - 1) * 1.5rem) / var(--per)); }
}
</style>
