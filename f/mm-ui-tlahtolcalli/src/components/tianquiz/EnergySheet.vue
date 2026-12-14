<template>
    <!-- Energía (al tocar el rayo del encabezado en Inicio y en los niveles; nunca dentro de una lección):
         cuánta hay, cuándo sube y cómo recuperarla (repaso rápido gratis o con tomīn). -->
    <Teleport to="body">
        <transition name="sheet-fade">
            <div v-if="open" class="fixed inset-0 z-[9000] flex items-end md:items-center justify-center bg-black/70"
                @click.self="close">
                <div role="dialog" aria-modal="true" aria-labelledby="energy-sheet-title"
                    class="sheet-panel w-full md:max-w-md bg-gradient-to-br from-surface-0 to-surface-2 rounded-t-2xl md:rounded-2xl px-5 pt-3 pb-6 border-2 border-surface-0 shadow-2xl text-white">
                    <div class="mx-auto w-10 h-1 rounded-full bg-gray-600 mb-4 md:hidden"></div>
                    <div class="flex items-center justify-between mb-3">
                        <h2 id="energy-sheet-title" class="text-xl font-bold">{{ $t('EnergySheet.energia') }}</h2>
                        <button type="button" class="tl-flat text-gray-400 hover:text-white text-2xl leading-none bg-transparent" :aria-label="$t('EnergySheet.cerrar')" @click="close">×</button>
                    </div>

                    <div class="rounded-xl border border-white/10 bg-gray-900/40 p-4 mb-4">
                        <div class="flex items-center gap-3">
                            <div class="w-12 h-12 rounded-full bg-cempasuchil-soft border-2 border-cempasuchil flex items-center justify-center">
                                <BoltIcon :size="28" />
                            </div>
                            <div class="flex-1">
                                <p class="font-extrabold text-2xl font-display leading-none text-cempasuchil">
                                    {{ current }} <span class="text-base text-gray-400 font-semibold">/ {{ max }}</span>
                                </p>
                                <p class="text-xs text-gray-300 mt-1">
                                    <template v-if="full">{{ $t('EnergySheet.tienesTodaTuEnergia') }}</template>
                                    <template v-else>{{ $t('EnergySheet.siguientePuntoEn') }} <b class="text-white">{{ nextIn }}</b> {{ $t('EnergySheet.llenaEn0', [fullIn]) }}</template>
                                </p>
                            </div>
                        </div>
                        <div class="mt-3 grid gap-[3px]" :style="{ gridTemplateColumns: `repeat(${max}, minmax(0, 1fr))` }" aria-hidden="true">
                            <span v-for="i in max" :key="i" class="h-2 rounded-full" :class="i <= current ? 'bg-cempasuchil' : 'bg-gray-700'"></span>
                        </div>
                    </div>

                    <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('EnergySheet.recuperarEnergia') }}</h3>
                    <div class="space-y-3">
                        <button type="button" :disabled="full || !repasoLeft" data-tl-sound="card" @click="goReview"
                            class="w-full flex items-center gap-3 text-left bg-turquesa-deep hover:bg-turquesa-deeper text-white py-3 px-4 rounded-lg disabled:opacity-50">
                            <span class="w-9 h-9 rounded-full bg-white/15 flex items-center justify-center font-extrabold text-sm">+{{ shop?.repasoEnergy ?? 2 }}</span>
                            <span class="flex-1">
                                <span class="block font-semibold">{{ $t('EnergySheet.repasoRapido') }}</span>
                                <span class="block text-xs text-turquesa-200">{{ repasoHint }}</span>
                            </span>
                            <span aria-hidden="true">›</span>
                        </button>
                        <div class="grid grid-cols-2 gap-3">
                            <button v-for="opt in buyOptions" :key="opt.item" type="button" :disabled="busy || full || !canPay(opt.price)"
                                class="border border-barro text-barro rounded-lg py-2.5 px-3 flex flex-col items-center disabled:opacity-50"
                                @click="purchase(opt.item)">
                                <span class="flex items-center gap-1 font-bold"><BoltIcon :size="16" />+{{ opt.amount }}</span>
                                <span class="flex items-center gap-1 text-xs text-gray-300"><TominIcon :size="14" />{{ opt.price ?? '…' }} {{ TOMIN }}</span>
                            </button>
                        </div>
                        <p v-if="msg" class="text-xs text-center" :class="err ? 'text-error' : 'text-turquesa'" role="status">{{ msg }}</p>
                        <div class="flex items-center justify-between text-xs px-1">
                            <span class="text-gray-400">{{ $t('EnergySheet.enTuCostal') }} <span class="text-barro font-semibold">{{ shop ? shop.tomin : '…' }} {{ TOMIN }}</span></span>
                            <router-link to="/app/tianquiz" class="text-turquesa font-semibold" @click="close">{{ $t('EnergySheet.irAlTianquiz') }}</router-link>
                        </div>
                    </div>
                </div>
            </div>
        </transition>
    </Teleport>
</template>

<script setup>
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import BoltIcon from './BoltIcon.vue'
import TominIcon from './TominIcon.vue'
import { useEnergyStore } from '../../stores/energy.js'
import { useAuthStore } from '../../stores/auth.js'
import { tianquiz, loadTianquiz, buy, TOMIN } from '../../data/tianquiz/tianquiz.js'
import { energyTiming } from '../../data/tianquiz/energyTiming.js'
import { feedback } from '../../data/app/feedback.js'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({ open: { type: Boolean, default: false } })
const emit = defineEmits(['update:open'])

const energy = useEnergyStore()
const router = useRouter()
const shop = computed(() => tianquiz.value)
const busy = ref(false)
const msg = ref('')
const err = ref(false)
const now = ref(Date.now())
let tick = null

const current = computed(() => energy.currentEnergy)
const max = computed(() => energy.maxEnergy)
const full = computed(() => current.value >= max.value)
const timing = computed(() => energyTiming(energy.energy, now.value, energy.lastSync))
const nextIn = computed(() => timing.value.nextIn)
const fullIn = computed(() => timing.value.fullIn)
const repasoLeft = computed(() => shop.value?.repasoLeft ?? 0)
const repasoHint = computed(() => {
    if (full.value) return tr('js.EnergySheet.tuEnergiaEstaLlena')
    if (shop.value && !repasoLeft.value) return tr('js.EnergySheet.yaHicisteLosDeHoy')
    return tr('js.EnergySheet.unosEjerciciosDeLoQue')
})
const buyOptions = computed(() => [
    { item: 'energia1', amount: 1, price: shop.value?.prices?.energia1 },
    { item: 'energia3', amount: 3, price: shop.value?.prices?.energia3 },
])
const canPay = (price) => shop.value && price != null && shop.value.tomin >= price

watch(() => props.open, (o) => {
    msg.value = ''
    if (o) {
        now.value = Date.now()
        tick = setInterval(() => { now.value = Date.now() }, 1000)
        // Energía al día (con los segundos para el siguiente punto) y el saldo de tomīn
        const userId = useAuthStore().user?.id
        if (userId) energy.initializeEnergy(userId)
        loadTianquiz(true).catch(() => { msg.value = tr('js.EnergySheet.sinConexionNoSePudo'); err.value = true })
    } else if (tick) {
        clearInterval(tick); tick = null
    }
}, { immediate: true })
onBeforeUnmount(() => { if (tick) clearInterval(tick) })

function close() { emit('update:open', false) }

function goReview() {
    close()
    router.push('/app/repaso')
}

async function purchase(item) {
    busy.value = true
    msg.value = ''
    try {
        await buy(item)
        feedback('claim')
        err.value = false
        msg.value = tr('js.EnergySheet.listoTuEnergiaSubio')
    } catch (e) {
        err.value = true
        msg.value = e?.offline ? tr('js.EnergySheet.sinConexionIntentaDeNuevo') : (e?.message || tr('js.EnergySheet.noSePudoComprar'))
    } finally {
        busy.value = false
    }
}
</script>

<style scoped>
.sheet-fade-enter-active, .sheet-fade-leave-active { transition: opacity .2s ease; }
.sheet-fade-enter-from, .sheet-fade-leave-to { opacity: 0; }
.sheet-fade-enter-active .sheet-panel { animation: sheet-up .25s ease-out; }
@keyframes sheet-up { from { transform: translateY(40px); } to { transform: translateY(0); } }
</style>
