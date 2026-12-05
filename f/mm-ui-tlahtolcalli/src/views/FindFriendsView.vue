<template>
    <div class="bg-surface-0 text-white pt-4">
        <Header variant="simple" title="Agregar amigos" show-back :back-route="backTo" class="pt-6 md:pt-5" />

        <main class="py-1 md:py-2 pb-20 md:pb-8 w-full max-w-xl mx-auto space-y-3">
            <section class="bg-gray-800 rounded-lg p-3 md:p-4">
                <label for="ff-q" class="sr-only">Nombre de usuario</label>
                <div class="relative">
                    <Search class="w-4 h-4 absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" aria-hidden="true" />
                    <input id="ff-q" ref="input" v-model="q" type="search" inputmode="search" autocomplete="off" autocapitalize="none"
                        spellcheck="false" maxlength="30" placeholder="Usuario"
                        class="w-full bg-surface-0 border border-gray-600 rounded-lg pl-9 pr-3 py-3 focus:outline-none focus:border-turquesa" />
                </div>
                <p class="text-xs text-gray-400 mt-2">Busca por nombre de usuario (mínimo 3 letras).</p>
            </section>

            <section class="bg-gray-800 rounded-lg p-3 md:p-4" aria-live="polite">
                <p v-if="state === 'idle'" class="py-6 text-center text-sm text-gray-400">
                    Escribe el usuario de la persona que quieres seguir, o comparte el tuyo.
                </p>
                <p v-else-if="state === 'loading'" class="py-6 text-center text-sm text-gray-400" role="status">Buscando…</p>
                <p v-else-if="state === 'error'" class="py-6 text-center text-sm text-gray-400">{{ errorMsg }}</p>
                <p v-else-if="!rows.length" class="py-6 text-center text-sm text-gray-300">Nadie con un usuario que empiece con «{{ term }}».</p>
                <ul v-else class="divide-y divide-gray-700/70">
                    <li v-for="r in rows" :key="r.username" class="flex items-center gap-3 py-2.5">
                        <router-link :to="`/app/u/${r.username}`" class="flex items-center gap-3 min-w-0 flex-1">
                            <UserAvatar :name="r.username" :size="40" />
                            <span class="min-w-0">
                                <span class="block truncate font-semibold">{{ r.username }}</span>
                                <span class="block text-xs text-gray-400">
                                    <span v-if="r.flag" class="mr-1" aria-hidden="true">{{ r.flag }}</span>Nivel {{ r.level }}
                                    <span v-if="r.followsMe" class="text-gray-500"> · te sigue</span>
                                </span>
                            </span>
                        </router-link>
                        <FollowButton v-if="r.relation !== 'accepted'" compact :username="r.username" :relation="r.relation"
                            :follows-me="r.followsMe" @change="(v) => (r.relation = v)" />
                        <span v-else class="text-xs text-gray-400 px-2">Siguiendo</span>
                    </li>
                </ul>
            </section>
        </main>
    </div>
</template>

<script setup>
// Buscar personas por nombre de usuario (empieza con…). Nunca por correo ni nombre real.
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Search } from 'lucide-vue-next'
import Header from '../components/vHeader.vue'
import UserAvatar from '../components/UserAvatar.vue'
import FollowButton from '../components/social/FollowButton.vue'
import { profilesApi } from '../api/apiClient.js'

const route = useRoute()
const router = useRouter()
const input = ref(null)
const q = ref(typeof route.query.q === 'string' ? route.query.q : '')
const term = ref('')
const rows = ref([])
const state = ref('idle')
const errorMsg = ref('')
let timer = null
let seq = 0

const backTo = computed(() => (window.history.state?.back ? window.history.state.back : '/app/perfil'))

async function run(value) {
    const t = value.trim().replace(/^@/, '')
    term.value = t
    router.replace({ query: t ? { q: t } : {} })
    if (t.length < 3) { state.value = 'idle'; rows.value = []; return }
    const mine = ++seq
    state.value = 'loading'
    try {
        const r = await profilesApi.search(t)
        if (mine !== seq) return
        rows.value = r || []
        state.value = 'ok'
    } catch (e) {
        if (mine !== seq) return
        errorMsg.value = e?.status === 429 ? 'Demasiadas búsquedas; espera un momento.' : 'No se pudo buscar. Revisa tu conexión.'
        state.value = 'error'
    }
}

watch(q, (v) => {
    clearTimeout(timer)
    timer = setTimeout(() => run(v), 400)
})
onMounted(() => {
    input.value?.focus()
    if (q.value) run(q.value)
})
onBeforeUnmount(() => clearTimeout(timer))
</script>
