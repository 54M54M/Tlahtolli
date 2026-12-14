<template>
    <!-- Amigos: Siguiendo / Seguidores (y, en mi perfil, Solicitudes) -->
    <section class="bg-gray-800 rounded-lg p-3 md:p-4" aria-labelledby="friends-title">
        <div class="flex items-center justify-between gap-3 mb-3">
            <h3 id="friends-title" class="font-bold">{{ $t('FriendsCard.amigos') }}</h3>
            <div v-if="isMe" class="flex items-center gap-3">
                <button type="button" class="inline-flex items-center gap-1 text-xs font-bold text-gray-300 hover:underline" @click="sharing = true">
                    <QrCode class="w-4 h-4" aria-hidden="true" />{{ $t('FriendsCard.compartir') }}
                </button>
                <router-link to="/app/amigos/buscar"
                    class="inline-flex items-center gap-1 text-xs font-bold text-turquesa hover:underline">
                    <UserPlus class="w-4 h-4" aria-hidden="true" />{{ $t('FriendsCard.agregarAmigos') }}
                </router-link>
            </div>
        </div>

        <div role="tablist" class="grid border-b border-gray-700 mb-2" :class="showRequests ? 'grid-cols-3' : 'grid-cols-2'">
            <button v-for="t in tabs" :key="t.value" role="tab" type="button" :aria-selected="tab === t.value"
                class="py-2 text-[11px] md:text-xs font-bold uppercase tracking-normal md:tracking-wider whitespace-nowrap transition-colors border-b-2 -mb-px px-0.5"
                :class="tab === t.value ? 'text-turquesa border-turquesa' : 'text-gray-400 border-transparent hover:text-gray-200'"
                @click="tab = t.value">
                <span class="relative">
                    {{ t.label }}
                    <span v-if="t.count" class="ml-1 inline-flex items-center justify-center min-w-[1.1rem] h-[1.1rem] px-1 rounded-full bg-error text-white text-[10px] leading-none align-middle">{{ t.count }}</span>
                </span>
            </button>
        </div>

        <!-- Solicitudes para seguirme (solo llegan si mi perfil es privado) -->
        <template v-if="tab === 'requests'">
            <p v-if="reqState === 'loading'" class="py-6 text-center text-sm text-gray-400" role="status">{{ $t('FriendsCard.cargando') }}</p>
            <div v-else-if="!requests.length" class="py-6 text-center">
                <p class="text-sm text-gray-300">{{ $t('FriendsCard.noTienesSolicitudesPendientes') }}</p>
                <p class="text-xs text-gray-400 mt-1">{{ $t('FriendsCard.tuPerfilEsPrivadoCuando') }}</p>
            </div>
            <ul v-else class="divide-y divide-gray-700/70">
                <li v-for="r in requests" :key="r.username" class="flex items-center gap-3 py-2.5">
                    <router-link :to="`/app/u/${r.username}`" class="flex items-center gap-3 min-w-0 flex-1">
                        <UserAvatar :name="r.username" :size="40" />
                        <span class="min-w-0">
                            <span class="block truncate font-semibold">{{ r.username }}</span>
                            <span class="block text-xs text-gray-400">
                                <span v-if="r.flag" class="mr-1" aria-hidden="true">{{ r.flag }}</span>{{ $t('FriendsCard.nivel0', [r.level]) }}
                            </span>
                        </span>
                    </router-link>
                    <button type="button" class="text-xs font-bold px-3 py-1.5 rounded-lg bg-turquesa-deep hover:bg-turquesa-deeper"
                        @click="accept(r)">{{ $t('FriendsCard.aceptar') }}</button>
                    <button type="button" class="text-xs font-bold px-3 py-1.5 rounded-lg border border-gray-600 hover:border-error hover:text-error"
                        @click="reject(r)">{{ $t('FriendsCard.rechazar') }}</button>
                </li>
            </ul>
        </template>

        <p v-else-if="state === 'loading'" class="py-6 text-center text-sm text-gray-400" role="status">{{ $t('FriendsCard.cargando') }}</p>
        <p v-else-if="state === 'error'" class="py-6 text-center text-sm text-gray-400">{{ $t('FriendsCard.noSePudoCargarLa') }}</p>
        <div v-else-if="!rows.length" class="py-6 text-center">
            <p class="text-sm text-gray-300">{{ emptyText }}</p>
            <template v-if="isMe">
                <p class="text-xs text-gray-400 mt-1">{{ $t('FriendsCard.aprenderEsMasDivertidoCon') }}</p>
                <router-link to="/app/amigos/buscar"
                    class="mt-3 inline-flex items-center gap-2 px-4 py-2.5 rounded-lg bg-turquesa-deep hover:bg-turquesa-deeper text-sm font-bold">
                    <UserPlus class="w-4 h-4" aria-hidden="true" />{{ $t('FriendsCard.agregarAmigos') }}
                </router-link>
            </template>
        </div>
        <ul v-else class="divide-y divide-gray-700/70">
            <li v-for="r in rows" :key="r.username" class="flex items-center gap-3 py-2.5">
                <router-link :to="r.relation === 'self' ? '/app/perfil' : `/app/u/${r.username}`" class="flex items-center gap-3 min-w-0 flex-1">
                    <UserAvatar :name="r.username" :size="40" />
                    <span class="min-w-0">
                        <span class="block truncate font-semibold">{{ r.username }}</span>
                        <span class="block text-xs text-gray-400">
                            <span v-if="r.flag" class="mr-1" aria-hidden="true">{{ r.flag }}</span>{{ $t('FriendsCard.nivel0', [r.level]) }}
                            <span v-if="r.followsMe && r.relation !== 'self'" class="text-gray-500"> {{ $t('FriendsCard.teSigue') }}</span>
                        </span>
                    </span>
                </router-link>
                <FollowButton v-if="r.relation === 'none' || (r.relation === 'pending')" compact
                    :username="r.username" :relation="r.relation" :follows-me="r.followsMe" @change="(v) => (r.relation = v)" />
                <button v-else-if="isMe && tab === 'followers'" type="button" :title="$t('FriendsCard.quitarSeguidor')"
                    class="text-xs text-gray-400 hover:text-error px-2 py-1" @click="reject(r, true)">{{ $t('FriendsCard.quitar') }}</button>
            </li>
        </ul>
        <button v-if="tab !== 'requests' && hasMore && state === 'ok'" type="button" class="w-full mt-2 text-xs font-bold text-turquesa py-2 hover:underline"
            @click="more">{{ $t('FriendsCard.verMas') }}</button>
        <ShareProfileModal v-if="isMe" :open="sharing" :username="username" @close="sharing = false" />
        <ConfirmDialog :open="!!removing" :title="$t('FriendsCard.quitarA0DeTus', [removing?.username])"
            :message="$t('FriendsCard.dejaraDeVerTuProgreso')" :confirm-text="$t('FriendsCard.quitar')" danger
            @confirm="confirmRemove" @cancel="removing = null" />
    </section>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { QrCode, UserPlus } from 'lucide-vue-next'
import ShareProfileModal from './ShareProfileModal.vue'
import UserAvatar from '../ui/UserAvatar.vue'
import FollowButton from './FollowButton.vue'
import ConfirmDialog from '../ui/ConfirmDialog.vue'
import { profilesApi } from '../../api/apiClient.js'
import { t as tr } from '../../i18n/index.js'

const PAGE = 30

const props = defineProps({
    username: { type: String, required: true },
    isMe: { type: Boolean, default: false },
    /** Mi perfil es privado: solo entonces llegan solicitudes y se muestra la pestaña */
    isPrivate: { type: Boolean, default: false },
    /** Pestaña abierta (al tocar los contadores) */
    initial: { type: String, default: 'following' },
})
const emit = defineEmits(['changed'])

const tab = ref(props.initial)
const rows = ref([])
const requests = ref([])
const state = ref('loading')
const hasMore = ref(false)
const reqState = ref('loading')
const removing = ref(null)

// Pestaña Solicitudes: solo en mi perfil y si es privado (o si aún quedara alguna pendiente)
const showRequests = computed(() => props.isMe && (props.isPrivate || requests.value.length > 0))
const tabs = computed(() => [
    { value: 'following', label: tr('js.FriendsCard.siguiendo') },
    { value: 'followers', label: tr('js.FriendsCard.seguidores') },
    ...(showRequests.value ? [{ value: 'requests', label: tr('js.FriendsCard.solicitudes'), count: requests.value.length }] : []),
])
watch(showRequests, (v) => { if (!v && tab.value === 'requests') tab.value = 'following' })

const emptyText = computed(() => {
    if (tab.value === 'following') return props.isMe ? tr('js.FriendsCard.todaviaNoSiguesANadie') : tr('js.FriendsCard.todaviaNoSigueANadie')
    return props.isMe ? tr('js.FriendsCard.todaviaNoTienesSeguidores') : tr('js.FriendsCard.todaviaNoTieneSeguidores')
})

async function load(reset = true) {
    if (tab.value === 'requests') { loadRequests(); return }
    if (reset) { rows.value = []; state.value = 'loading' }
    try {
        const fn = tab.value === 'following' ? profilesApi.following : profilesApi.followers
        const list = (await fn(props.username, rows.value.length)) ?? []
        rows.value = reset ? list : [...rows.value, ...list]
        hasMore.value = list.length === PAGE
        state.value = 'ok'
    } catch {
        state.value = 'error'
    }
}
const more = () => load(false)

async function loadRequests() {
    if (!props.isMe) return
    if (!requests.value.length) reqState.value = 'loading'
    try { requests.value = (await profilesApi.requests()) ?? [] } catch { requests.value = [] } finally { reqState.value = 'ok' }
}

async function accept(r) {
    try {
        await profilesApi.accept(r.username)
        requests.value = requests.value.filter((x) => x !== r)
        emit('changed')
        if (tab.value === 'followers') load()
    } catch { }
}
async function reject(r, existing = false) {
    if (existing) { removing.value = r; return }
    await remove(r, false)
}
async function confirmRemove() {
    const r = removing.value
    removing.value = null
    if (r) await remove(r, true)
}
async function remove(r, existing) {
    try {
        await profilesApi.removeFollower(r.username)
        if (existing) rows.value = rows.value.filter((x) => x !== r)
        else requests.value = requests.value.filter((x) => x !== r)
        emit('changed')
    } catch { }
}

const sharing = ref(false)

defineExpose({ open: (t) => { tab.value = t } })
watch(tab, () => load())
watch(() => props.username, () => { load(); loadRequests() })
onMounted(() => { load(); if (tab.value !== 'requests') loadRequests() })
</script>
