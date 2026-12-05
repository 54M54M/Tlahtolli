<template>
    <!-- Amigos: Siguiendo / Seguidores (y, en mi perfil, las solicitudes si es privado) -->
    <section class="bg-gray-800 rounded-lg p-3 md:p-4" aria-labelledby="friends-title">
        <div class="flex items-center justify-between gap-3 mb-3">
            <h3 id="friends-title" class="font-bold">Amigos</h3>
            <div v-if="isMe" class="flex items-center gap-3">
                <button type="button" class="text-xs font-bold text-gray-300 hover:underline" @click="share">
                    {{ copied ? '¡Enlace copiado!' : 'Compartir' }}
                </button>
                <router-link to="/app/amigos/buscar"
                    class="inline-flex items-center gap-1 text-xs font-bold text-turquesa hover:underline">
                    <UserPlus class="w-4 h-4" aria-hidden="true" />Agregar amigos
                </router-link>
            </div>
        </div>

        <!-- Solicitudes (perfil privado) -->
        <div v-if="isMe && requests.length" class="mb-4 rounded-lg border border-cempasuchil/30 bg-cempasuchil/5 p-3">
            <p class="text-sm font-bold mb-2">Solicitudes para seguirte</p>
            <ul class="space-y-2">
                <li v-for="r in requests" :key="r.username" class="flex items-center gap-3">
                    <router-link :to="`/app/u/${r.username}`" class="flex items-center gap-3 min-w-0 flex-1">
                        <UserAvatar :name="r.username" :size="36" />
                        <span class="truncate font-semibold">{{ r.username }}</span>
                    </router-link>
                    <button type="button" class="text-xs font-bold px-3 py-1.5 rounded-lg bg-turquesa-deep hover:bg-turquesa-deeper"
                        @click="accept(r)">Aceptar</button>
                    <button type="button" class="text-xs font-bold px-3 py-1.5 rounded-lg border border-gray-600 hover:border-error hover:text-error"
                        @click="reject(r)">Rechazar</button>
                </li>
            </ul>
        </div>

        <div role="tablist" class="grid grid-cols-2 border-b border-gray-700 mb-2">
            <button v-for="t in TABS" :key="t.value" role="tab" type="button" :aria-selected="tab === t.value"
                class="py-2 text-xs font-bold uppercase tracking-wider transition-colors border-b-2 -mb-px"
                :class="tab === t.value ? 'text-turquesa border-turquesa' : 'text-gray-400 border-transparent hover:text-gray-200'"
                @click="tab = t.value">{{ t.label }}</button>
        </div>

        <p v-if="state === 'loading'" class="py-6 text-center text-sm text-gray-400" role="status">Cargando…</p>
        <p v-else-if="state === 'error'" class="py-6 text-center text-sm text-gray-400">No se pudo cargar la lista.</p>
        <div v-else-if="!rows.length" class="py-6 text-center">
            <p class="text-sm text-gray-300">{{ emptyText }}</p>
            <template v-if="isMe">
                <p class="text-xs text-gray-400 mt-1">Aprender es más divertido con amigos.</p>
                <router-link to="/app/amigos/buscar"
                    class="mt-3 inline-flex items-center gap-2 px-4 py-2.5 rounded-lg bg-turquesa-deep hover:bg-turquesa-deeper text-sm font-bold">
                    <UserPlus class="w-4 h-4" aria-hidden="true" />Agregar amigos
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
                            <span v-if="r.flag" class="mr-1" aria-hidden="true">{{ r.flag }}</span>Nivel {{ r.level }}
                            <span v-if="r.followsMe && r.relation !== 'self'" class="text-gray-500"> · te sigue</span>
                        </span>
                    </span>
                </router-link>
                <FollowButton v-if="r.relation === 'none' || (r.relation === 'pending')" compact
                    :username="r.username" :relation="r.relation" :follows-me="r.followsMe" @change="(v) => (r.relation = v)" />
                <button v-else-if="isMe && tab === 'followers'" type="button" title="Quitar seguidor"
                    class="text-xs text-gray-400 hover:text-error px-2 py-1" @click="reject(r, true)">Quitar</button>
            </li>
        </ul>
        <button v-if="hasMore && state === 'ok'" type="button" class="w-full mt-2 text-xs font-bold text-turquesa py-2 hover:underline"
            @click="more">Ver más</button>
    </section>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { UserPlus } from 'lucide-vue-next'
import UserAvatar from '../UserAvatar.vue'
import FollowButton from './FollowButton.vue'
import { profilesApi } from '../../api/apiClient.js'

const PAGE = 30
const TABS = [{ value: 'following', label: 'Siguiendo' }, { value: 'followers', label: 'Seguidores' }]

const props = defineProps({
    username: { type: String, required: true },
    isMe: { type: Boolean, default: false },
    /** Pestaña abierta (al tocar los contadores) */
    initial: { type: String, default: 'following' },
})
const emit = defineEmits(['changed'])

const tab = ref(props.initial)
const rows = ref([])
const requests = ref([])
const state = ref('loading')
const hasMore = ref(false)
const copied = ref(false)

const emptyText = computed(() => {
    if (tab.value === 'following') return props.isMe ? 'Todavía no sigues a nadie.' : 'Todavía no sigue a nadie.'
    return props.isMe ? 'Todavía no tienes seguidores.' : 'Todavía no tiene seguidores.'
})

async function load(reset = true) {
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
    try { requests.value = (await profilesApi.requests()) ?? [] } catch { requests.value = [] }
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
    if (existing && !confirm(`¿Quitar a @${r.username} de tus seguidores?`)) return
    try {
        await profilesApi.removeFollower(r.username)
        if (existing) rows.value = rows.value.filter((x) => x !== r)
        else requests.value = requests.value.filter((x) => x !== r)
        emit('changed')
    } catch { }
}

async function share() {
    const url = `${window.location.origin}/app/u/${encodeURIComponent(props.username)}`
    try {
        if (navigator.share) await navigator.share({ title: 'Mi perfil en Tlahtolcalli', url })
        else { await navigator.clipboard.writeText(url); copied.value = true; setTimeout(() => (copied.value = false), 2000) }
    } catch { /* canceló */ }
}

defineExpose({ open: (t) => { tab.value = t } })
watch(tab, () => load())
watch(() => props.username, () => { load(); loadRequests() })
onMounted(() => { load(); loadRequests() })
</script>
