<template>
    <!-- Tianquiz (de tianquiztli): donde se gastan los tomīn. Se llega desde la hoja de energía y desde el chimalli en Racha. -->
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" title="Tianquiz" show-back history-back back-route="/app" class="pt-6 md:pt-5" />

        <main class="pt-2 pb-24 md:pb-8 w-full md:max-w-md mx-auto space-y-5">
            <!-- Saldo -->
            <div class="flex items-center justify-center gap-2">
                <span class="flex items-center gap-1.5 px-3 py-1 rounded-full bg-barro/20 text-barro font-semibold text-sm">
                    <TominIcon :size="18" />{{ shop ? shop.tomin : '…' }} {{ TOMIN }}
                </span>
                <span class="flex items-center gap-1.5 px-3 py-1 rounded-full bg-cempasuchil/20 text-cempasuchil font-semibold text-sm">
                    <BoltIcon :size="16" />{{ energy.currentEnergy }} / {{ energy.maxEnergy }}
                </span>
            </div>

            <p v-if="loadError" class="text-center text-sm text-gray-400" role="status">{{ loadError }}</p>
            <p v-if="msg" class="text-center text-sm" :class="err ? 'text-error' : 'text-turquesa'" role="status">{{ msg }}</p>

            <template v-if="shop">
                <!-- Chimalli -->
                <section>
                    <h3 class="text-sm text-gray-400 mb-2 px-1">Protege tu racha</h3>
                    <div class="bg-gray-800 rounded-lg p-4">
                        <div class="flex gap-3 items-center">
                            <div class="w-14 h-14 rounded-xl bg-azul-maya/15 border border-azul-maya/40 flex items-center justify-center">
                                <ChimalliIcon :size="40" />
                            </div>
                            <div class="flex-1">
                                <p class="font-bold">Chimalli</p>
                                <p class="text-xs text-gray-300">Cuida tu racha un día que no estudies. Se usa solo.</p>
                            </div>
                        </div>
                        <div class="mt-3 flex items-center gap-2">
                            <div class="flex gap-1" :aria-label="`${shop.chimalli} de ${shop.chimalliMax} chimalli`">
                                <span v-for="i in shop.chimalliMax" :key="i" class="w-7 h-7 rounded-lg flex items-center justify-center"
                                    :class="i <= shop.chimalli ? 'bg-azul-maya/20 border border-azul-maya/50' : 'border border-dashed border-gray-500'">
                                    <ChimalliIcon v-if="i <= shop.chimalli" :size="20" />
                                </span>
                            </div>
                            <span class="text-xs text-gray-400 flex-1">{{ shop.chimalli }} de {{ shop.chimalliMax }} · uno gratis cada lunes</span>
                            <button type="button" :disabled="busy || shop.chimalli >= shop.chimalliMax || shop.tomin < shop.prices.chimalli"
                                class="border border-barro text-barro rounded-lg py-1.5 px-3 text-sm font-semibold flex items-center gap-1 disabled:opacity-50"
                                :aria-label="`Comprar chimalli por ${shop.prices.chimalli} ${TOMIN}`" @click="purchase('chimalli')">
                                <TominIcon :size="16" />{{ shop.prices.chimalli }}
                            </button>
                        </div>
                    </div>
                </section>

                <!-- Energía -->
                <section>
                    <h3 class="text-sm text-gray-400 mb-2 px-1">Recupera energía</h3>
                    <div class="bg-gray-800 rounded-lg divide-y divide-line">
                        <div v-for="opt in energyOptions" :key="opt.item" class="flex items-center gap-3 p-4">
                            <div class="w-11 h-11 rounded-xl bg-cempasuchil-soft flex items-center justify-center">
                                <BoltIcon v-for="n in opt.icons" :key="n" :size="opt.icons > 1 ? 20 : 24" :class="{ '-mr-1.5': n < opt.icons }" />
                            </div>
                            <div class="flex-1"><p class="font-semibold">+{{ opt.amount }} de energía</p><p class="text-xs text-gray-400">{{ opt.hint }}</p></div>
                            <button type="button" :disabled="busy || energyFull || shop.tomin < opt.price"
                                class="border border-barro text-barro rounded-lg py-1.5 px-3 text-sm font-semibold flex items-center gap-1 disabled:opacity-50"
                                :aria-label="`Comprar ${opt.amount} de energía por ${opt.price} ${TOMIN}`" @click="purchase(opt.item)">
                                <TominIcon :size="16" />{{ opt.price }}
                            </button>
                        </div>
                        <router-link to="/app/repaso" class="flex items-center gap-3 p-4" :class="{ 'pointer-events-none opacity-50': energyFull || !shop.repasoLeft }"
                            data-tl-sound="card">
                            <div class="w-11 h-11 rounded-xl bg-turquesa-soft flex items-center justify-center font-extrabold text-turquesa">+{{ shop.repasoEnergy }}</div>
                            <div class="flex-1">
                                <p class="font-semibold">Repaso rápido</p>
                                <p class="text-xs text-gray-400">Gratis · te quedan {{ shop.repasoLeft }} hoy</p>
                            </div>
                            <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
                        </router-link>
                    </div>
                    <p v-if="energyFull" class="text-xs text-gray-400 mt-2 px-1">Tu energía está llena.</p>
                </section>

                <!-- Cómo se ganan -->
                <section>
                    <h3 class="text-sm text-gray-400 mb-2 px-1">¿Cómo gano {{ TOMIN }}?</h3>
                    <div class="bg-gray-800 rounded-lg p-4 text-sm text-gray-300 space-y-1.5">
                        <p v-for="row in earnRows" :key="row.label" class="flex justify-between">
                            <span>{{ row.label }}</span><span class="text-barro font-semibold">+{{ row.amount }}</span>
                        </p>
                        <p v-if="shop.earnings?.logroPorcentaje > 0" class="flex justify-between">
                            <span>Desbloquear un logro</span><span class="text-barro font-semibold">{{ shop.earnings.logroPorcentaje }} % de su EXP</span>
                        </p>
                        <p class="pt-2 text-xs text-gray-400">Retos de racha</p>
                        <div class="flex flex-wrap gap-1.5">
                            <span v-for="g in goals" :key="g.days" class="text-xs px-2 py-1 rounded-full bg-gray-900/60 border border-white/10">
                                {{ g.days }} días <span class="text-barro font-semibold">+{{ g.amount }}</span>
                            </span>
                        </div>
                        <p class="pt-2 text-xs text-gray-500">Los {{ TOMIN }} solo se ganan jugando.</p>
                    </div>
                </section>
            </template>
        </main>
    </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import Header from '../../components/layout/vHeader.vue'
import TominIcon from '../../components/tianquiz/TominIcon.vue'
import ChimalliIcon from '../../components/tianquiz/ChimalliIcon.vue'
import BoltIcon from '../../components/tianquiz/BoltIcon.vue'
import { useEnergyStore } from '../../stores/energy.js'
import { useAuthStore } from '../../stores/auth.js'
import { tianquiz, loadTianquiz, buy, TOMIN } from '../../data/tianquiz/tianquiz.js'
import { feedback } from '../../data/app/feedback.js'

const energy = useEnergyStore()
const shop = computed(() => tianquiz.value)
const busy = ref(false)
const msg = ref('')
const err = ref(false)
const loadError = ref('')

const energyFull = computed(() => energy.currentEnergy >= energy.maxEnergy)
const energyOptions = computed(() => [
    { item: 'energia1', amount: 1, icons: 1, price: shop.value.prices.energia1, hint: 'Para un par de ejercicios' },
    { item: 'energia3', amount: 3, icons: 2, price: shop.value.prices.energia3, hint: 'Sale más barato' },
])
const earnRows = computed(() => {
    const e = shop.value.earnings || {}
    return [
        { label: 'Terminar una lección', amount: e.leccion },
        { label: 'Repasar una lección', amount: e.repasoLeccion },
        { label: 'Sin errores', amount: e.sinErrores },
        { label: 'Nivel rápido', amount: e.nivelRapido },
        { label: 'Subir de nivel', amount: e.nivel },
    ].filter(r => r.amount > 0)
})
const goals = computed(() => Object.entries(shop.value.goals || {})
    .map(([days, amount]) => ({ days: Number(days), amount }))
    .filter(g => g.amount > 0)
    .sort((a, b) => a.days - b.days))

onMounted(async () => {
    const userId = useAuthStore().user?.id
    if (userId) energy.initializeEnergy(userId)
    try {
        await loadTianquiz(true)
    } catch (e) {
        loadError.value = e?.offline ? 'Sin conexión. Abre el Tianquiz cuando vuelva el internet.' : 'No se pudo cargar el Tianquiz.'
    }
})

const DONE = {
    chimalli: '¡Listo! Tienes un chimalli más.',
    energia1: '¡Listo! Tu energía subió.',
    energia3: '¡Listo! Tu energía subió.',
}

async function purchase(item) {
    busy.value = true
    msg.value = ''
    try {
        await buy(item)
        feedback('claim')
        err.value = false
        msg.value = DONE[item]
    } catch (e) {
        err.value = true
        msg.value = e?.offline ? 'Sin conexión. Intenta de nuevo con internet.' : (e?.message || 'No se pudo comprar.')
    } finally {
        busy.value = false
    }
}
</script>
