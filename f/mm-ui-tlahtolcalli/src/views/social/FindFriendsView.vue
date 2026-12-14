<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('FindFriendsView.agregarAmigos')" show-back history-back back-route="/app/perfil" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-20 md:pb-8 w-full md:max-w-xl mx-auto space-y-4">
            <section class="bg-gray-800 rounded-lg p-3 md:p-4">
                <label for="ff-q" class="sr-only">{{ $t('FindFriendsView.nombreDeUsuario') }}</label>
                <div class="relative">
                    <Search class="w-4 h-4 absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" aria-hidden="true" />
                    <input id="ff-q" ref="input" v-model="q" type="search" inputmode="search" autocomplete="off" autocapitalize="none"
                        spellcheck="false" maxlength="30" :placeholder="$t('FindFriendsView.usuario')"
                        class="w-full bg-surface-0 border border-gray-600 rounded-lg pl-9 pr-3 py-3 focus:outline-none focus:border-turquesa" />
                </div>
                <p class="text-xs text-gray-400 mt-2">{{ $t('FindFriendsView.buscaPorNombreDeUsuario') }}</p>
            </section>

            <!-- Sin búsqueda: personas que quizá conozcas -->
            <section v-if="state === 'idle'" class="bg-gray-800 rounded-lg p-3 md:p-4" aria-labelledby="ff-sug">
                <h3 id="ff-sug" class="text-xs font-bold uppercase tracking-wider text-gray-400 mb-1">{{ $t('FindFriendsView.personasQueQuizaConozcas') }}</h3>
                <div v-if="offline && !sug.items.length" class="py-6 text-center space-y-1" role="status">
                    <img :src="offImage" alt="" class="mx-auto h-24 object-contain">
                    <p class="text-sm font-semibold text-white">{{ $t('FindFriendsView.sinConexion') }}</p>
                    <p class="text-xs text-gray-400">{{ $t('FindFriendsView.lasSugerenciasApareceranCuandoVuelva') }}</p>
                </div>
                <p v-else-if="sug.state === 'loading' && !sug.items.length" class="py-6 text-center text-sm text-gray-400" role="status">{{ $t('FindFriendsView.cargando') }}</p>
                <p v-else-if="!sug.items.length" class="py-6 text-center text-sm text-gray-400">
                    {{ $t('FindFriendsView.aunNoHaySugerenciasEscribe') }}
                </p>
                <template v-else>
                    <ul class="divide-y divide-gray-700/70">
                        <PersonRow v-for="p in sug.items" :key="p.username" :person="p" suggestion />
                    </ul>
                    <button v-if="sug.hasMore" type="button" :disabled="sug.state === 'loading'"
                        class="w-full mt-2 text-xs font-bold text-turquesa py-2 hover:underline disabled:opacity-50" @click="moreSuggestions">
                        {{ sug.state === 'loading' ? $t('FindFriendsView.cargando') : $t('FindFriendsView.verMas') }}
                    </button>
                </template>
            </section>

            <section v-else class="bg-gray-800 rounded-lg p-3 md:p-4" aria-live="polite">
                <p v-if="state === 'loading'" class="py-6 text-center text-sm text-gray-400" role="status">{{ $t('FindFriendsView.buscando') }}</p>
                <p v-else-if="state === 'error'" class="py-6 text-center text-sm text-gray-400">{{ errorMsg }}</p>
                <p v-else-if="!rows.length" class="py-6 text-center text-sm text-gray-300">{{ $t('FindFriendsView.nadieConUnUsuarioQue', [term]) }}</p>
                <ul v-else class="divide-y divide-gray-700/70">
                    <PersonRow v-for="r in rows" :key="r.username" :person="r" />
                </ul>
            </section>
        </main>
    </div>
</template>

<script setup>
// Buscar personas por nombre de usuario (empieza con…). Nunca por correo ni nombre real.
import { onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Search } from 'lucide-vue-next'
import Header from '../../components/layout/vHeader.vue'
import PersonRow from '../../components/social/PersonRow.vue'
import { profilesApi } from '../../api/apiClient.js'
import { offline } from '../../offline/status.js'
import { toch, TOCH_SIN_CONEXION } from '../../data/app/toch.js'
import { t as tr } from '../../i18n/index.js'

const offImage = toch(TOCH_SIN_CONEXION)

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

// Sugerencias de 10 en 10 (GET /profiles/me/suggestions)
const sug = reactive({ items: [], hasMore: false, state: 'idle' })
async function loadSuggestions(offset = 0) {
    sug.state = 'loading'
    try {
        const r = await profilesApi.suggestions(offset)
        const items = r?.items || []
        sug.items = offset ? [...sug.items, ...items.filter((x) => !sug.items.some((y) => y.username === x.username))] : items
        sug.hasMore = !!r?.hasMore
    } catch { /* sin conexión: se queda lo que había */ } finally {
        sug.state = 'idle'
    }
}
const moreSuggestions = () => loadSuggestions(sug.items.length)
// Al volver el internet se cargan las sugerencias que faltaron
watch(offline, (off) => { if (!off && !sug.items.length) loadSuggestions() })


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
        errorMsg.value = e?.status === 429 ? tr('js.FindFriendsView.demasiadasBusquedasEsperaUnMomento') : tr('js.FindFriendsView.noSePudoBuscarRevisa')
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
    loadSuggestions()
})
onBeforeUnmount(() => clearTimeout(timer))
</script>
