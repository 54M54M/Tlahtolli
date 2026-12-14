<template>
    <!-- Novedades: lo de tus amigos (se siguen entre sí). Para ti · Rachas con amigos · Tabla de la semana · De tus amigos -->
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('NovedadesView.novedades')" class="pt-6 md:pt-5" />

        <main class="pt-2 pb-24 md:pb-8 w-full md:max-w-md mx-auto space-y-5">
            <p v-if="state === 'loading'" class="py-10 text-center text-sm text-gray-400" role="status">{{ $t('NovedadesView.cargando') }}</p>
            <p v-else-if="state === 'error'" class="py-10 text-center text-sm text-gray-400" role="status">
                {{ $t('NovedadesView.noSePudieronCargarLas') }} <button type="button" class="text-turquesa font-semibold hover:underline" @click="load">{{ $t('NovedadesView.reintentar') }}</button>
            </p>

            <!-- Sin amigos ni nada pendiente -->
            <div v-else-if="empty" class="flex flex-col items-center text-center px-4 pt-8">
                <div class="w-24 h-24 rounded-full bg-gray-800 flex items-center justify-center text-turquesa mb-5">
                    <NovedadesIcon cls="w-12 h-12" />
                </div>
                <h2 class="text-xl font-bold mb-2">{{ $t('NovedadesView.aunNoHayNovedades') }}</h2>
                <p class="text-gray-300 text-sm mb-6">
                    {{ $t('NovedadesView.sigueAOtrasPersonasY') }}
                </p>
                <router-link to="/app/amigos/buscar" class="w-full max-w-xs bg-turquesa-deep hover:bg-turquesa-deeper text-white font-bold py-3 rounded-lg">
                    {{ $t('NovedadesView.buscarAmigos') }}
                </router-link>
            </div>

            <template v-else-if="data">
                <p v-if="msg" class="text-center text-sm" :class="err ? 'text-error' : 'text-turquesa'" role="status">{{ msg }}</p>

                <!-- Para ti: invitaciones a racha y solicitudes para seguirte -->
                <section v-if="data.invites.length || data.requests.length" aria-labelledby="nv-para-ti">
                    <h2 id="nv-para-ti" class="text-sm text-gray-400 mb-2 px-1">{{ $t('NovedadesView.paraTi') }}</h2>
                    <div class="space-y-2">
                        <div v-for="i in data.invites" :key="'i' + i.id" class="rounded-lg bg-azul-maya/10 border border-azul-maya/40 p-3">
                            <div class="flex items-center gap-3">
                                <router-link :to="`/app/u/${i.username}`"><UserAvatar :name="i.username" :size="40" /></router-link>
                                <p class="flex-1 text-sm"><b>@{{ i.username }}</b> {{ $t('NovedadesView.teInvitoAUnaRacha') }}</p>
                            </div>
                            <div class="grid grid-cols-2 gap-2 mt-3">
                                <button type="button" class="bg-turquesa-deep hover:bg-turquesa-deeper text-white rounded-lg py-2 text-sm font-bold disabled:opacity-60"
                                    :disabled="busy" @click="acceptStreak(i)">{{ $t('NovedadesView.aceptar') }}</button>
                                <button type="button" class="border border-line text-gray-300 hover:text-white rounded-lg py-2 text-sm font-semibold disabled:opacity-60"
                                    :disabled="busy" @click="declineStreak(i)">{{ $t('NovedadesView.ahoraNo') }}</button>
                            </div>
                        </div>
                        <div v-for="r in data.requests" :key="'r' + r.username" class="rounded-lg bg-gray-800 p-3 flex items-center gap-3">
                            <router-link :to="`/app/u/${r.username}`"><UserAvatar :name="r.username" :size="40" /></router-link>
                            <p class="flex-1 min-w-0 text-sm"><b>@{{ r.username }}</b> {{ $t('NovedadesView.quiereSeguirte') }}</p>
                            <button type="button" class="bg-turquesa-deep hover:bg-turquesa-deeper text-white rounded-lg px-3 py-1.5 text-sm font-bold disabled:opacity-60"
                                :disabled="busy" @click="acceptRequest(r)">{{ $t('NovedadesView.aceptar') }}</button>
                            <button type="button" class="text-gray-400 hover:text-error px-1 text-lg leading-none" :aria-label="$t('NovedadesView.rechazarSolicitud')"
                                :disabled="busy" @click="rejectRequest(r)">✕</button>
                        </div>
                    </div>
                </section>

                <!-- Rachas con amigos -->
                <section v-if="data.friends || data.streaks.length" aria-labelledby="nv-rachas">
                    <h2 id="nv-rachas" class="text-sm text-gray-400 mb-2 px-1">{{ $t('NovedadesView.rachasConAmigos') }}</h2>
                    <div class="rounded-lg bg-gray-800 p-3">
                        <p v-if="!data.streaks.length" class="text-sm text-gray-300 pb-1">
                            {{ $t('NovedadesView.invitaAUnAmigoSu') }}
                        </p>
                        <div v-for="(s, idx) in data.streaks" :key="s.id" class="flex items-center gap-3 py-1.5" :class="idx ? 'border-t border-line' : ''">
                            <span class="flex -space-x-2 shrink-0">
                                <UserAvatar :name="myName" :size="30" />
                                <UserAvatar :name="s.username" :size="30" />
                            </span>
                            <span class="flex-1 min-w-0">
                                <span class="block font-semibold truncate">{{ $t('NovedadesView.con0', [s.username]) }}</span>
                                <span class="block text-xs" :class="streakToday(s).done ? 'text-turquesa' : 'text-gray-400'">{{ streakToday(s).text }}</span>
                            </span>
                            <span v-if="s.status === 'active'" class="flex items-center gap-1 font-extrabold text-amber-300">
                                <StreakFlame :size="20" :days="s.length" :muted="!(s.meToday && s.friendToday)" />{{ s.length }}
                            </span>
                            <button v-else type="button" class="text-xs text-gray-400 hover:text-error px-1" @click="cancelStreak(s)">{{ $t('NovedadesView.cancelar') }}</button>
                        </div>
                        <button v-if="data.friends" type="button"
                            class="mt-2 w-full border border-turquesa/60 text-turquesa hover:bg-turquesa/10 rounded-lg py-2 text-sm font-semibold"
                            @click="openInvite">{{ $t('NovedadesView.invitarAUnaRacha') }}</button>
                    </div>
                </section>

                <!-- Tabla de la semana -->
                <section v-if="data.friends && data.week?.rows?.length" aria-labelledby="nv-tabla">
                    <div class="flex items-center justify-between mb-2 px-1">
                        <h2 id="nv-tabla" class="text-sm text-gray-400">{{ $t('NovedadesView.tablaDeLaSemana') }}</h2>
                        <span class="text-[11px] text-gray-400">{{ endsIn(data.week.endsAt, now) }}</span>
                    </div>
                    <div class="rounded-lg bg-gray-800 p-2">
                        <ol class="space-y-0.5">
                            <li v-for="r in data.week.rows" :key="r.username" class="flex items-center gap-3 px-3 py-1.5 rounded-lg"
                                :class="r.me ? 'bg-turquesa/15 border border-turquesa/40' : ''">
                                <span class="w-6 text-center font-bold" :class="r.rank <= 3 ? 'text-amber-300' : 'text-gray-400'">{{ medal(r.rank) }}</span>
                                <UserAvatar :name="r.username" :size="30" />
                                <span class="flex-1 truncate" :class="r.me ? 'font-bold text-turquesa' : 'font-semibold'">{{ r.me ? $t('NovedadesView.tu') : '@' + r.username }}</span>
                                <span class="text-sm font-bold text-cempasuchil">{{ $t('NovedadesView.n0Exp', [r.xp]) }}</span>
                            </li>
                        </ol>
                        <p class="text-[11px] text-gray-500 mt-1.5 text-center">{{ $t('NovedadesView.amigosQueSeSiguenEntre') }}</p>
                    </div>
                </section>

                <!-- De tus amigos -->
                <section v-if="data.feed.length" aria-labelledby="nv-feed">
                    <h2 id="nv-feed" class="text-sm text-gray-400 mb-2 px-1">{{ $t('NovedadesView.deTusAmigos') }}</h2>
                    <ul class="rounded-lg bg-gray-800 px-3 py-1">
                        <li v-for="(f, idx) in data.feed" :key="f.type + (f.id ?? f.username + f.at)" class="flex items-center gap-3 py-2.5"
                            :class="idx ? 'border-t border-line' : ''">
                            <router-link :to="`/app/u/${f.username}`" class="shrink-0"><UserAvatar :name="f.username" :size="40" /></router-link>
                            <span class="flex-1 min-w-0">
                                <span class="block text-sm"><b>@{{ f.username }}</b> {{ feedText(f) }}</span>
                                <span class="block text-[11px] text-gray-500">{{ ago(f.at, now) }}<template v-if="f.fives"> · {{ f.fives }} 🙌</template></span>
                            </span>
                            <template v-if="f.type === 'event'">
                                <span v-if="f.mine" class="text-xs font-semibold text-turquesa px-2 shrink-0">{{ $t('NovedadesView.chocaste') }}</span>
                                <button v-else type="button" class="border border-turquesa/60 text-turquesa hover:bg-turquesa/10 rounded-lg px-3 py-1.5 text-sm font-semibold shrink-0"
                                    @click="highFive(f)">{{ $t('NovedadesView.chocar') }}</button>
                            </template>
                        </li>
                    </ul>
                </section>
                <p v-else-if="data.friends" class="text-center text-xs text-gray-500 px-6">
                    {{ $t('NovedadesView.cuandoTusAmigosSubanDe') }}
                </p>
            </template>
        </main>

        <!-- Invitar a una racha: amigos mutuos sin racha conmigo -->
        <Teleport to="body">
        <div v-if="inviting" class="fixed inset-0 z-[60] bg-black/60 flex items-end md:items-center justify-center" @click.self="inviting = false">
            <div class="bg-surface-1 w-full md:max-w-sm rounded-t-2xl md:rounded-2xl p-4 pb-[max(1rem,env(safe-area-inset-bottom))] max-h-[75vh] flex flex-col" role="dialog" aria-modal="true" aria-labelledby="nv-inv-title">
                <div class="flex items-center justify-between mb-2">
                    <h3 id="nv-inv-title" class="font-bold">{{ $t('NovedadesView.invitarAUnaRacha2') }}</h3>
                    <button type="button" class="text-gray-400 hover:text-white text-xl leading-none px-1" :aria-label="$t('NovedadesView.cerrar')" @click="inviting = false">✕</button>
                </div>
                <p class="text-xs text-gray-400 mb-2">{{ $t('NovedadesView.laRachaCreceCadaDia') }}</p>
                <p v-if="invitables === null" class="py-6 text-center text-sm text-gray-400" role="status">{{ $t('NovedadesView.cargando') }}</p>
                <p v-else-if="!invitables.length" class="py-6 text-center text-sm text-gray-300">{{ $t('NovedadesView.yaTienesRachaConTodos') }}</p>
                <ul v-else class="overflow-y-auto divide-y divide-gray-700/70">
                    <li v-for="p in invitables" :key="p.username" class="flex items-center gap-3 py-2">
                        <UserAvatar :name="p.username" :size="36" />
                        <span class="flex-1 truncate font-semibold">@{{ p.username }}</span>
                        <button type="button" class="bg-turquesa-deep hover:bg-turquesa-deeper text-white rounded-lg px-3 py-1.5 text-sm font-bold disabled:opacity-60"
                            :disabled="busy" @click="invite(p)">{{ $t('NovedadesView.invitar') }}</button>
                    </li>
                </ul>
            </div>
        </div>
        </Teleport>
    </div>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import Header from '../../components/layout/vHeader.vue'
import UserAvatar from '../../components/ui/UserAvatar.vue'
import StreakFlame from '../../components/streak/StreakFlame.vue'
import NovedadesIcon from '../../components/social/NovedadesIcon.vue'
import { novedadesApi, profilesApi } from '../../api/apiClient.js'
import { useAuthStore } from '../../stores/auth'
import { markNoticeSeen, refreshNotice } from '../../data/social/socialNotice.js'
import { ago, endsIn, feedText, isEmpty, medal, streakToday } from '../../data/social/novedades.js'
import { onAccountRefresh } from '../../data/account/freshness.js'
import { t as tr } from '../../i18n/index.js'

const auth = useAuthStore()
const myName = computed(() => auth.user?.username || '')

const data = ref(null)
const state = ref('loading')
const busy = ref(false)
const msg = ref('')
const err = ref(false)
const now = ref(Date.now())
const empty = computed(() => state.value === 'ok' && isEmpty(data.value))

function normalize(d) {
    return {
        requests: d?.requests ?? [],
        invites: d?.invites ?? [],
        streaks: d?.streaks ?? [],
        week: d?.week ?? null,
        feed: d?.feed ?? [],
        friends: d?.friends ?? 0,
    }
}

async function load() {
    if (!data.value) state.value = 'loading'
    try {
        data.value = normalize(await novedadesApi.get())
        state.value = 'ok'
        now.value = Date.now()
        // Al abrir Novedades se apaga el puntito rojo
        await refreshNotice()
        markNoticeSeen()
    } catch {
        if (!data.value) state.value = 'error'
    }
}

function say(text, isErr = false) {
    msg.value = text
    err.value = isErr
    setTimeout(() => { if (msg.value === text) msg.value = '' }, 3500)
}

async function run(fn, ok) {
    if (busy.value) return
    busy.value = true
    try {
        await fn()
        if (ok) say(ok)
    } catch (e) {
        say(e?.message || tr('js.NovedadesView.noSePudoIntentaDe'), true)
    } finally {
        busy.value = false
    }
}

const acceptStreak = (i) => run(async () => { await novedadesApi.accept(i.id); await load() }, tr('js.NovedadesView.rachaCon0EnMarcha', [i.username]))
const declineStreak = (i) => run(async () => {
    await novedadesApi.remove(i.id)
    data.value.invites = data.value.invites.filter((x) => x !== i)
})
const cancelStreak = (s) => run(async () => {
    await novedadesApi.remove(s.id)
    data.value.streaks = data.value.streaks.filter((x) => x !== s)
})
const acceptRequest = (r) => run(async () => {
    await profilesApi.accept(r.username)
    data.value.requests = data.value.requests.filter((x) => x !== r)
}, tr('js.NovedadesView.ahora0TeSigue', [r.username]))
const rejectRequest = (r) => run(async () => {
    await profilesApi.removeFollower(r.username)
    data.value.requests = data.value.requests.filter((x) => x !== r)
})

async function highFive(f) {
    f.mine = true
    f.fives = (f.fives || 0) + 1
    try {
        const res = await novedadesApi.highFive(f.id)
        if (res) f.fives = res.fives
    } catch (e) {
        f.mine = false
        f.fives = Math.max(0, f.fives - 1)
        say(e?.message || tr('js.NovedadesView.noSePudoChocarLa'), true)
    }
}

// Invitar a una racha
const inviting = ref(false)
const invitables = ref(null)
async function openInvite() {
    inviting.value = true
    invitables.value = null
    try { invitables.value = (await novedadesApi.invitables()) ?? [] } catch { invitables.value = [] }
}
const invite = (p) => run(async () => {
    await novedadesApi.invite(p.username)
    inviting.value = false
    await load()
}, `Invitaste a @${p.username}`)

// Los «hace 2 h» se actualizan solos
let tick = null
onMounted(() => {
    load()
    tick = setInterval(() => { now.value = Date.now() }, 60000)
})
const offRefresh = onAccountRefresh(load)
onBeforeUnmount(() => { clearInterval(tick); offRefresh() })
</script>
