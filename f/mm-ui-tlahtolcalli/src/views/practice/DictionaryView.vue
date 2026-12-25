<template>
    <!-- Diccionario (Centro de práctica): las palabras de las unidades que ya abriste, con buscador, filtro por nivel
         y su desglose al tocarlas. Gratis: no gasta energía ni da tomīn. -->
    <div class="bg-surface-0 text-white">
        <Header variant="simple" :title="$t('PracticeView.diccionario')" show-back history-back back-route="/app/practica" class="pt-6 md:pt-5" />

        <main class="pt-2 md:pt-8 pb-24 md:pb-8 w-full md:max-w-xl mx-auto">
            <!-- Cargando -->
            <div v-if="loading" class="flex items-center justify-center h-64">
                <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-white"></div>
            </div>

            <p v-else-if="error" class="text-center text-gray-400 mt-10 px-4">{{ error }}</p>

            <template v-else>
                <!-- Buscador -->
                <label class="relative block">
                    <span class="sr-only">{{ $t('DictionaryView.buscar') }}</span>
                    <Search class="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-gray-400" aria-hidden="true" />
                    <input v-model="text" type="search" :placeholder="$t('DictionaryView.buscaEnElIdioma', [languageName])"
                        class="w-full bg-gray-800 border border-line rounded-lg pl-9 pr-3 py-2.5 text-sm text-white placeholder-gray-500 focus:outline-none focus:border-turquesa" />
                </label>

                <!-- Filtro por nivel -->
                <div class="flex gap-2 mt-3 overflow-x-auto pb-1" role="group" :aria-label="$t('DictionaryView.filtrarPorNivel')">
                    <button type="button" @click="level = null" :aria-pressed="level === null"
                        class="shrink-0 text-xs px-3 py-1.5 rounded-full"
                        :class="level === null ? 'bg-turquesa/20 text-turquesa font-bold' : 'bg-gray-800 text-gray-300'">
                        {{ $t('DictionaryView.todas') }}
                    </button>
                    <button v-for="n in levels" :key="n" type="button" @click="level = n" :aria-pressed="level === n"
                        class="shrink-0 text-xs px-3 py-1.5 rounded-full"
                        :class="level === n ? 'bg-turquesa/20 text-turquesa font-bold' : 'bg-gray-800 text-gray-300'">
                        {{ $t('DictionaryView.nivel0', [n]) }}
                    </button>
                </div>

                <h2 class="mt-4 mb-2 px-1 text-sm font-bold">{{ $t('DictionaryView.palabras0', [results.length]) }}</h2>

                <p v-if="!entries.length" class="text-center text-gray-400 mt-8 px-4 text-sm">{{ $t('DictionaryView.aunNoHayPalabras') }}</p>
                <p v-else-if="!results.length" class="text-center text-gray-400 mt-8 px-4 text-sm">{{ $t('DictionaryView.sinResultados', [text]) }}</p>

                <!-- Lista: al tocar una palabra se abre su desglose -->
                <ul v-else class="bg-gray-800 rounded-lg divide-y divide-gray-700 overflow-hidden" translate="no">
                    <li v-for="e in results" :key="e.word">
                        <button type="button" class="w-full text-left px-4 py-3" :class="{ 'bg-surface-2/60': openWord === e.word }"
                            :aria-expanded="openWord === e.word" @click="toggle(e.word)">
                            <span class="flex items-start gap-2">
                                <span class="flex-1 min-w-0">
                                    <span class="block font-semibold">{{ e.word }}</span>
                                    <span class="block text-sm text-gray-400">{{ e.translation }}</span>
                                    <span v-if="e.pronunciation" class="block text-xs text-turquesa mt-0.5">{{ e.pronunciation }}</span>
                                </span>
                                <ChevronDown v-if="e.breakdown" class="w-4 h-4 mt-1 text-gray-500 transition-transform"
                                    :class="{ 'rotate-180': openWord === e.word }" aria-hidden="true" />
                            </span>
                            <span v-if="openWord === e.word && e.breakdown" class="block mt-2 bg-surface-0 rounded-lg px-3 py-2 text-sm text-gray-200 space-y-0.5">
                                <span v-for="[piece, meaning] in breakdownParts(e.breakdown)" :key="piece" class="block">
                                    <span class="font-semibold">{{ piece }}</span><template v-if="meaning"> = {{ meaning }}</template>
                                </span>
                            </span>
                        </button>
                    </li>
                </ul>
            </template>
        </main>
    </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { ChevronDown, Search } from 'lucide-vue-next'
import Header from '../../components/layout/vHeader.vue'
import { useAuthStore } from '../../stores/auth'
import { loadDictionary, searchDictionary, breakdownParts } from '../../data/learning/dictionary.js'
import { t as tr } from '../../i18n/index.js'

const authStore = useAuthStore()
const languageName = computed(() => authStore.selectedLangObj?.langName || tr('js.DictionaryView.elIdioma'))

const loading = ref(true)
const error = ref('')
const entries = ref([])
const text = ref('')
const level = ref(null)
const openWord = ref(null)

const levels = computed(() => [...new Set(entries.value.map(e => e.level))].sort((a, b) => a - b))
const results = computed(() => searchDictionary(entries.value, { text: text.value, level: level.value }))

function toggle(word) {
    openWord.value = openWord.value === word ? null : word
}

onMounted(async () => {
    try {
        entries.value = await loadDictionary()
    } catch (e) {
        error.value = e?.offline ? tr('js.DictionaryView.sinConexion') : (e?.message || tr('js.DictionaryView.noSePudoCargar'))
    } finally {
        loading.value = false
    }
})
</script>
