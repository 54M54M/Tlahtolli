<template>
    <!-- Tianquiz (de tianquiztli): donde se gastan los tomīn. Se llega desde la hoja de energía y desde el chimalli en Racha. -->
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('TianquizView.tianquiz')" show-back history-back back-route="/app" class="pt-6 md:pt-5" />

        <main class="pt-2 pb-24 md:pb-8 w-full md:max-w-md mx-auto space-y-5">
            <!-- Saldo -->
            <div class="flex items-center justify-center gap-2">
                <span class="flex items-center gap-1.5 px-3 py-1 rounded-full bg-barro/20 text-barro font-semibold text-sm">
                    <TominIcon :size="18" />{{ shop ? shop.tomin : '…' }} {{ TOMIN }}
                </span>
                <span class="flex items-center gap-1.5 px-3 py-1 rounded-full bg-cempasuchil/20 text-cempasuchil font-semibold text-sm">
                    <BoltIcon :size="16" /><template v-if="energy.unlimited">∞</template><template v-else>{{ energy.currentEnergy }} / {{ energy.maxEnergy }}</template>
                </span>
            </div>

            <p v-if="loadError" class="text-center text-sm text-gray-400" role="status">{{ loadError }}</p>
            <p v-if="msg" class="text-center text-sm" :class="err ? 'text-error' : 'text-turquesa'" role="status">{{ msg }}</p>
            <p v-if="shop?.plusBonus > 0" class="text-center text-sm text-[#f2c14e]" role="status">{{ $t('TianquizView.recibiste0TominPlus', [shop.plusBonus]) }}</p>

            <template v-if="shop">
                <!-- Chimalli -->
                <section>
                    <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('TianquizView.protegeTuRacha') }}</h3>
                    <div class="bg-gray-800 rounded-lg p-4">
                        <div class="flex gap-3 items-center">
                            <div class="w-14 h-14 rounded-xl bg-azul-maya/15 border border-azul-maya/40 flex items-center justify-center">
                                <ChimalliIcon :size="40" />
                            </div>
                            <div class="flex-1">
                                <p class="font-bold">{{ $t('TianquizView.chimalli') }}</p>
                                <p class="text-xs text-gray-300">{{ $t('TianquizView.cuidaTuRachaUnDia') }}</p>
                            </div>
                        </div>
                        <div class="mt-3 flex items-center gap-2">
                            <div class="flex gap-1" :aria-label="$t('TianquizView.n0De1Chimalli', [shop.chimalli, shop.chimalliMax])">
                                <span v-for="i in shop.chimalliMax" :key="i" class="w-7 h-7 rounded-lg flex items-center justify-center"
                                    :class="i <= shop.chimalli ? 'bg-azul-maya/20 border border-azul-maya/50' : 'border border-dashed border-gray-500'">
                                    <ChimalliIcon v-if="i <= shop.chimalli" :size="20" />
                                </span>
                            </div>
                            <span class="text-xs text-gray-400 flex-1">{{ $t('TianquizView.n0De1UnoGratis', [shop.chimalli, shop.chimalliMax]) }}</span>
                            <button type="button" :disabled="busy || shop.chimalli >= shop.chimalliMax || shop.tomin < shop.prices.chimalli"
                                class="border border-barro text-barro rounded-lg py-1.5 px-3 text-sm font-semibold flex items-center gap-1 disabled:opacity-50"
                                :aria-label="$t('TianquizView.comprarChimalliPor01', [shop.prices.chimalli, TOMIN])" @click="purchase('chimalli')">
                                <TominIcon :size="16" />{{ shop.prices.chimalli }}
                            </button>
                        </div>
                    </div>
                </section>

                <!-- Energía -->
                <section>
                    <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('TianquizView.recuperaEnergia') }}</h3>
                    <div class="bg-gray-800 rounded-lg divide-y divide-line">
                        <div v-for="opt in energyOptions" :key="opt.item" class="flex items-center gap-3 p-4">
                            <div class="w-11 h-11 rounded-xl bg-cempasuchil-soft flex items-center justify-center">
                                <BoltIcon v-for="n in opt.icons" :key="n" :size="opt.icons > 1 ? 20 : 24" :class="{ '-mr-1.5': n < opt.icons }" />
                            </div>
                            <div class="flex-1"><p class="font-semibold">{{ $t('TianquizView.n0DeEnergia', [opt.amount]) }}</p><p class="text-xs text-gray-400">{{ opt.hint }}</p></div>
                            <button type="button" :disabled="busy || energyFull || shop.tomin < opt.price"
                                class="border border-barro text-barro rounded-lg py-1.5 px-3 text-sm font-semibold flex items-center gap-1 disabled:opacity-50"
                                :aria-label="$t('TianquizView.comprar0DeEnergiaPor', [opt.amount, opt.price, TOMIN])" @click="purchase(opt.item)">
                                <TominIcon :size="16" />{{ opt.price }}
                            </button>
                        </div>
                        <router-link to="/app/repaso" class="flex items-center gap-3 p-4" :class="{ 'pointer-events-none opacity-50': energyFull || !shop.repasoLeft }"
                            data-tl-sound="card">
                            <div class="w-11 h-11 rounded-xl bg-turquesa-soft flex items-center justify-center font-extrabold text-turquesa">+{{ shop.repasoEnergy }}</div>
                            <div class="flex-1">
                                <p class="font-semibold">{{ $t('TianquizView.repasoRapido') }}</p>
                                <p class="text-xs text-gray-400">{{ $t('TianquizView.gratisTeQuedan0Hoy', [shop.repasoLeft]) }}</p>
                            </div>
                            <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
                        </router-link>
                    </div>
                    <p v-if="energy.unlimited" class="text-xs text-[#f2c14e] mt-2 px-1">{{ $t('TianquizView.energiaIlimitadaPlus') }}</p>
                    <p v-else-if="energyFull" class="text-xs text-gray-400 mt-2 px-1">{{ $t('TianquizView.tuEnergiaEstaLlena') }}</p>
                </section>

                <!-- Repaso de errores: las palabras que más falla (views/tianquiz/MistakesReviewView.vue) -->
                <section>
                    <router-link to="/app/repaso-errores" class="bg-gray-800 rounded-lg flex items-center gap-3 p-4"
                        :class="{ 'pointer-events-none opacity-50': !mistakesCount }" data-tl-sound="card">
                        <div class="w-11 h-11 rounded-xl bg-error/15 flex items-center justify-center font-extrabold text-error" aria-hidden="true">↻</div>
                        <div class="flex-1">
                            <p class="font-semibold">{{ $t('TianquizView.repasaTusErrores') }}</p>
                            <p class="text-xs text-gray-400">{{ mistakesCount ? $t('TianquizView.palabrasQueMasFallas0', [mistakesCount, shop.errorsReward ?? 3]) : $t('TianquizView.sinErroresPorRepasar') }}</p>
                        </div>
                        <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
                    </router-link>
                </section>

                <!-- Marcos del perfil -->
                <section>
                    <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('TianquizView.paraTuPerfil') }}</h3>
                    <div class="bg-gray-800 rounded-lg p-4">
                        <div class="flex items-center gap-3">
                            <UserAvatar :name="username" :size="60" frame="cacao" />
                            <div class="flex-1 min-w-0">
                                <p class="font-bold">{{ $t('TianquizView.marcoCacao') }}</p>
                                <p class="text-xs text-gray-300">{{ $t('TianquizView.unMarcoParaTuAvatar') }}</p>
                            </div>
                            <span v-if="cacaoOwned" class="text-sm font-semibold text-turquesa">{{ $t('TianquizView.yaEsTuyo') }}</span>
                            <button v-else type="button" :disabled="busy || shop.tomin < (shop.framePrice ?? 150)"
                                class="border border-barro text-barro rounded-lg py-1.5 px-3 text-sm font-semibold flex items-center gap-1 disabled:opacity-50"
                                @click="buyFrame">
                                <TominIcon :size="16" />{{ shop.framePrice ?? 150 }}
                            </button>
                        </div>
                        <button type="button" class="mt-3 text-sm font-bold text-turquesa hover:underline" @click="picker = true">{{ $t('TianquizView.verMarcos') }}</button>
                    </div>
                    <FramePicker :open="picker" :username="username" @close="picker = false; loadFrames()" />
                </section>

                <!-- Cómo se ganan -->
                <section>
                    <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('TianquizView.comoGano0', [TOMIN]) }}</h3>
                    <div class="bg-gray-800 rounded-lg p-4 text-sm text-gray-300 space-y-1.5">
                        <p v-for="row in earnRows" :key="row.label" class="flex justify-between">
                            <span>{{ row.label }}</span><span class="text-barro font-semibold">+{{ row.amount }}</span>
                        </p>
                        <p v-if="shop.earnings?.logroPorcentaje > 0" class="flex justify-between">
                            <span>{{ $t('TianquizView.desbloquearUnLogro') }}</span><span class="text-barro font-semibold">{{ $t('TianquizView.n0DeSuExp', [shop.earnings.logroPorcentaje]) }}</span>
                        </p>
                        <p class="pt-2 text-xs text-gray-400">{{ $t('TianquizView.retosDeRacha') }}</p>
                        <div class="flex flex-wrap gap-1.5">
                            <span v-for="g in goals" :key="g.days" class="text-xs px-2 py-1 rounded-full bg-gray-900/60 border border-white/10">
                                {{ $t('TianquizView.n0Dias', [g.days]) }} <span class="text-barro font-semibold">+{{ g.amount }}</span>
                            </span>
                        </div>
                        <p class="pt-2 text-xs text-gray-500">{{ $t('TianquizView.los0SoloSeGanan', [TOMIN]) }}</p>
                    </div>
                </section>

                <SupportPlans :plan="shop.plan" :username="username" :email="email" :support-minutes="10" />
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
import { t as tr } from '../../i18n/index.js'
import UserAvatar from '../../components/ui/UserAvatar.vue'
import FramePicker from '../../components/account/FramePicker.vue'
import SupportPlans from '../../components/tianquiz/SupportPlans.vue'
import { framesApi, mistakesApi } from '../../api/apiClient.js'

const energy = useEnergyStore()
const shop = computed(() => tianquiz.value)
const busy = ref(false)
const msg = ref('')
const err = ref(false)
const loadError = ref('')

const energyFull = computed(() => energy.unlimited || energy.currentEnergy >= energy.maxEnergy)
const auth = useAuthStore()
const username = computed(() => auth.user?.username || '')
const email = computed(() => auth.user?.email || '')
const picker = ref(false)
const cacaoOwned = ref(false)
const mistakesCount = ref(0)

async function loadFrames() {
    try {
        const c = await framesApi.catalog()
        cacaoOwned.value = !!c?.frames?.find((f) => f.id === 'cacao')?.owned
        if (shop.value && typeof c?.tomin === 'number') shop.value.tomin = c.tomin
    } catch { /* sin conexión: el botón de compra sigue */ }
}

async function buyFrame() {
    busy.value = true
    msg.value = ''
    try {
        const c = await framesApi.buy('cacao')
        cacaoOwned.value = true
        if (typeof c?.tomin === 'number') shop.value.tomin = c.tomin
        feedback('claim')
        err.value = false
        msg.value = tr('js.FramePicker.yaEsTuyo')
    } catch (e) {
        err.value = true
        msg.value = e?.offline ? tr('js.TianquizView.sinConexionIntentaDeNuevo') : (e?.message || tr('js.TianquizView.noSePudoComprar'))
    } finally {
        busy.value = false
    }
}
const energyOptions = computed(() => [
    { item: 'energia1', amount: 1, icons: 1, price: shop.value.prices.energia1, hint: tr('js.TianquizView.paraUnParDeEjercicios') },
    { item: 'energia3', amount: 3, icons: 2, price: shop.value.prices.energia3, hint: tr('js.TianquizView.saleMasBarato') },
])
const earnRows = computed(() => {
    const e = shop.value.earnings || {}
    return [
        { label: tr('js.TianquizView.terminarUnaLeccion'), amount: e.leccion },
        { label: tr('js.TianquizView.repasarUnaLeccion'), amount: e.repasoLeccion },
        { label: tr('js.TianquizView.sinErrores'), amount: e.sinErrores },
        { label: tr('js.TianquizView.nivelRapido'), amount: e.nivelRapido },
        { label: tr('js.TianquizView.subirDeNivel'), amount: e.nivel },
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
        loadFrames()
        mistakesApi.list().then((l) => { mistakesCount.value = Array.isArray(l) ? l.length : 0 }).catch(() => {})
        if (location.hash === '#apoyo') setTimeout(() => document.getElementById('apoyo')?.scrollIntoView({ behavior: 'smooth' }), 50)
    } catch (e) {
        loadError.value = e?.offline ? tr('js.TianquizView.sinConexionAbreElTianquiz') : tr('js.TianquizView.noSePudoCargarEl')
    }
})

const DONE = {
    chimalli: tr('js.TianquizView.listoTienesUnChimalliMas'),
    energia1: tr('js.TianquizView.listoTuEnergiaSubio'),
    energia3: tr('js.TianquizView.listoTuEnergiaSubio'),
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
        msg.value = e?.offline ? tr('js.TianquizView.sinConexionIntentaDeNuevo') : (e?.message || tr('js.TianquizView.noSePudoComprar'))
    } finally {
        busy.value = false
    }
}
</script>
