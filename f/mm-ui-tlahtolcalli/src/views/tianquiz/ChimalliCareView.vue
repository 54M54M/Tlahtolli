<template>
    <!-- «Tu chimalli cuidó tu racha»: vista completa al abrir la app, una vez por cada día cuidado (data/tianquiz/chimalliCare.js) -->
    <div class="fixed inset-0 z-40 bg-surface-0 text-white flex flex-col md:items-center">
        <div class="flex-1 flex flex-col items-center justify-center text-center px-6 w-full md:max-w-md">
            <div class="relative mb-6">
                <span class="absolute inset-2 rounded-full blur-2xl bg-azul-maya/30" aria-hidden="true"></span>
                <ChimalliIcon :size="150" class="relative" />
            </div>
            <h1 class="text-3xl font-extrabold font-display text-azul-maya mb-3">{{ $t('ChimalliCareView.tuChimalliCuidoTuRacha') }}</h1>
            <p class="text-gray-300 mb-5">
                {{ $t('ChimalliCareView.n0PeroTuRachaDe', [text]) }} <b class="text-amber-300">{{ streakLabel }}</b> {{ $t('ChimalliCareView.sigueEnPie') }}
            </p>
            <div class="flex items-center gap-2 text-sm text-gray-300 bg-gray-800 rounded-full px-4 py-2">
                <ChimalliIcon :size="18" />
                {{ $t('ChimalliCareView.teQuedan', { n: left, max }, left) }}<template v-if="next">&nbsp;{{ $t('ChimalliCareView.otroEl0', [next]) }}</template>
            </div>
        </div>
        <div class="p-5 w-full pb-[max(1.25rem,env(safe-area-inset-bottom))] md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0 md:border-t md:border-gray-700">
            <div class="w-full flex flex-col gap-3 md:flex-row md:max-w-2xl md:mx-auto md:p-[4px]">
                <button type="button" class="w-full bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-4 md:py-3 rounded-lg uppercase"
                    @click="close">{{ $t('ChimalliCareView.continuar') }}</button>
            </div>
        </div>
    </div>
</template>

<script setup>
import { computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import ChimalliIcon from '../../components/tianquiz/ChimalliIcon.vue'
import { care, careText, markCareSeen } from '../../data/tianquiz/chimalliCare.js'
import { nextFreeLabel } from '../../data/tianquiz/tianquiz.js'
import { t as tr } from '../../i18n/index.js'

const router = useRouter()
const c = computed(() => care.value || {})
const text = computed(() => careText(c.value.days))
const streakLabel = computed(() => (c.value.streak === 1 ? tr('js.ChimalliCareView.n1Dia') : tr('js.ChimalliCareView.n0Dias', [c.value.streak ?? 0])))
const left = computed(() => c.value.chimalli ?? 0)
const max = computed(() => c.value.chimalliMax ?? 2)
// Solo si le falta alguno: «el lunes 14 de dic. llega otro»
const next = computed(() => (left.value < max.value ? nextFreeLabel(c.value.nextFree) : ''))

onMounted(() => { if (!care.value) router.replace('/app') })

async function close() {
    await markCareSeen()
    router.replace('/app')
}
</script>
