<template>
    <!-- Tabla de la semana: grupo de hasta 13 personas de todos los idiomas, se reinicia cada lunes (LeagueService).
         Separadores: ↑ termina la zona de primeros puestos, ↓ empieza la de últimos. Sin EXP: renglón en rojo.
         Alguien con quien hay un bloqueo sale con avatar y nombre genérico; al tocarlo, «Algo no salió bien». -->
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('WeeklyTableView.tablaDeLaSemana')" class="pt-6 md:pt-5" />
        <main class="pt-2 pb-24 md:pb-8 w-full md:max-w-xl mx-auto">
            <p v-if="data?.status === 'member'" class="-mt-1 mb-3 text-center text-sm text-gray-400">{{ endsIn(data.endsAt, now) }}</p>
            <p v-if="state === 'loading'" class="py-10 text-center text-sm text-gray-400" role="status">{{ $t('WeeklyTableView.cargando') }}</p>
            <p v-else-if="state === 'error'" class="py-10 text-center text-sm text-gray-400" role="status">
                {{ $t('WeeklyTableView.noSePudoCargarLa') }} <button type="button" class="text-turquesa font-semibold hover:underline" @click="load">{{ $t('WeeklyTableView.reintentar') }}</button>
            </p>

            <!-- En pausa: 2 semanas sin EXP; entra en cuanto haga una lección -->
            <div v-else-if="data?.status === 'paused'" class="flex flex-col items-center text-center px-4 pt-10">
                <img :src="pausedImg" alt="" class="h-44 object-contain mb-5 select-none" draggable="false">
                <h2 class="text-xl font-bold mb-2">{{ $t('WeeklyTableView.aunNoEstasEnLa') }}</h2>
                <p class="text-gray-300 text-sm mb-6">{{ $t('WeeklyTableView.hazUnaLeccionParaEntrar') }}</p>
                <router-link to="/app" class="w-full max-w-xs bg-turquesa-deep hover:bg-turquesa-deeper text-white font-bold py-3 rounded-lg">
                    {{ $t('WeeklyTableView.empezarLeccion') }}
                </router-link>
            </div>

            <template v-else-if="data">
                <div class="rounded-lg bg-gray-800 p-2">
                    <ol>
                        <template v-for="(r, i) in data.rows" :key="i">
                            <li>
                                <button type="button" class="tl-flat w-full flex items-center gap-3 px-3 py-1.5 rounded-lg text-left"
                                    :class="r.me ? 'bg-turquesa/15 border border-turquesa/40' : r.xp === 0 ? 'bg-error/10 hover:bg-error/15' : 'hover:bg-gray-700'"
                                    @click="open(r)">
                                    <span class="w-6 text-center font-bold shrink-0" :class="r.rank <= 3 ? 'text-amber-300' : 'text-gray-400'">{{ medal(r.rank) }}</span>
                                    <span v-if="r.generic" class="w-[30px] h-[30px] rounded-full bg-gray-700 flex items-center justify-center shrink-0" aria-hidden="true">
                                        <UserRound class="w-4 h-4 text-gray-400" />
                                    </span>
                                    <UserAvatar v-else :name="r.username" :size="30" />
                                    <span class="flex-1 truncate" :class="r.me ? 'font-bold text-turquesa' : 'font-semibold'">{{ rowName(r, $t('WeeklyTableView.tu'), $t('WeeklyTableView.usuario')) }}</span>
                                    <span class="text-sm font-bold" :class="r.xp === 0 ? 'text-error' : 'text-cempasuchil'">{{ $t('WeeklyTableView.n0Exp', [r.xp]) }}</span>
                                </button>
                            </li>
                            <li v-if="separatorAfter(i, data.rows.length, data.top, data.bottom)" class="flex items-center gap-2 mx-3 my-1" aria-hidden="true">
                                <span class="flex-1 h-px bg-gray-600"></span>
                                <ArrowUp v-if="separatorAfter(i, data.rows.length, data.top, data.bottom) === 'up'" class="w-4 h-4 text-turquesa" />
                                <ArrowDown v-else class="w-4 h-4 text-error" />
                                <span class="flex-1 h-px bg-gray-600"></span>
                            </li>
                        </template>
                    </ol>
                </div>
                <p class="text-[11px] text-gray-500 mt-1.5 text-center">{{ $t('WeeklyTableView.n0PersonasDeTodosLos', [data.rows.length]) }}</p>
            </template>
        </main>

        <!-- Perfil de alguien con quien hay un bloqueo: mismo diseño que «Sin conexión» -->
        <div v-if="blockedOpen" role="alertdialog" aria-labelledby="wt-err-title"
            class="fixed inset-0 md:left-60 lg:right-96 z-[25] pb-16 md:pb-0 bg-surface-0/95 backdrop-blur-sm flex items-center justify-center px-6">
            <div class="max-w-sm w-full text-center space-y-4">
                <img :src="errorImg" alt="" class="mx-auto h-44 object-contain">
                <h2 id="wt-err-title" class="text-2xl font-bold font-display text-white">{{ $t('WeeklyTableView.algoNoSalioBien') }}</h2>
                <p class="text-gray-400">{{ $t('WeeklyTableView.intentaMasTarde') }}</p>
                <button type="button" class="tl-duo w-full bg-turquesa-deep hover:bg-turquesa-deeper text-white font-bold py-3 rounded-lg"
                    @click="blockedOpen = false">{{ $t('WeeklyTableView.volver') }}</button>
            </div>
        </div>

        <!-- «¡Quedaste en 2.º lugar!»: al entrar, una vez, si la semana pasada quedó en 1.º, 2.º o 3.º. Diseño de ConfirmDialog -->
        <Teleport to="body">
            <div v-if="result" class="fixed inset-0 z-[120] flex items-end md:items-center justify-center bg-black/60 md:p-4"
                role="dialog" aria-modal="true" aria-labelledby="wt-res-title" @click.self="closeResult" @keydown.esc="closeResult">
                <div class="w-full md:max-w-sm bg-gray-800 border-t md:border border-gray-700 md:rounded-2xl p-5 text-center">
                    <img :src="prizeImg" alt="" class="mx-auto w-32 mb-3 select-none" draggable="false">
                    <h3 id="wt-res-title" class="text-lg font-bold">{{ $t('WeeklyTableView.quedasteEn' + result.rank) }}</h3>
                    <p class="text-sm text-gray-400 mt-1">{{ $t('WeeklyTableView.laSemanaPasadaSumaste0', [result.xp]) }}</p>
                    <button ref="resultBtn" type="button" class="mt-5 w-full py-3 rounded-lg font-semibold text-white bg-turquesa-deep hover:bg-turquesa-deeper"
                        @click="closeResult">{{ $t('WeeklyTableView.continuar') }}</button>
                </div>
            </div>
        </Teleport>
    </div>
</template>

<script setup>
import { nextTick, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ArrowDown, ArrowUp, UserRound } from 'lucide-vue-next'
import Header from '../../components/layout/vHeader.vue'
import UserAvatar from '../../components/ui/UserAvatar.vue'
import { leagueApi } from '../../api/apiClient.js'
import { endsIn, medal } from '../../data/social/novedades.js'
import { rowName, separatorAfter } from '../../data/social/weeklyTable.js'
import { toch, tochRandom, TOCH_PREMIO, TOCH_SIN_CONEXION } from '../../data/app/toch.js'
import { onAccountRefresh } from '../../data/account/freshness.js'

const router = useRouter()
const data = ref(null)
const state = ref('loading')
const now = ref(Date.now())
const result = ref(null)
const resultBtn = ref(null)
const blockedOpen = ref(false)
const pausedImg = tochRandom()
const errorImg = toch(TOCH_SIN_CONEXION)
const prizeImg = toch(TOCH_PREMIO)

async function load() {
    if (!data.value) state.value = 'loading'
    try {
        const d = await leagueApi.get()
        data.value = { status: d?.status ?? 'paused', rows: d?.rows ?? [], top: d?.top ?? 0, bottom: d?.bottom ?? 0, endsAt: d?.endsAt }
        state.value = 'ok'
        now.value = Date.now()
        if (d?.result && !result.value) {
            result.value = d.result
            await nextTick()
            resultBtn.value?.focus()
        }
    } catch {
        if (!data.value) state.value = 'error'
    }
}

/** Tocar un renglón: mi perfil, el de la otra persona o, si es genérico, «Algo no salió bien». */
function open(r) {
    if (r.generic) blockedOpen.value = true
    else if (r.me) router.push('/app/perfil')
    else router.push(`/app/u/${r.username}`)
}

function closeResult() {
    result.value = null
    leagueApi.resultSeen().catch(() => {})
}

// «Termina en …» se actualiza solo
let tick = null
onMounted(() => {
    load()
    tick = setInterval(() => { now.value = Date.now() }, 60000)
})
const offRefresh = onAccountRefresh(load)
onBeforeUnmount(() => { clearInterval(tick); offRefresh() })
</script>
