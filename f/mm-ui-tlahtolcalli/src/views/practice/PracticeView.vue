<template>
    <!-- Centro de práctica: práctica fuera de las lecciones con palabras ya vistas (botón «Más» de la barra). -->
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('MoreSheet.centroDePractica')" class="pt-6 md:pt-5" />  <!-- sin flecha: se llega desde la barra (evita el bucle de regreso) -->

        <main class="pt-2 pb-24 md:pb-8 w-full md:max-w-xl mx-auto space-y-3">
            <p class="text-sm text-gray-400 px-1 mb-2">{{ $t('PracticeView.practicaFueraDeLasLecciones') }}</p>

            <router-link to="/app/practica/memorama" class="bg-gray-800 rounded-lg flex items-center gap-3 p-4" data-tl-sound="card">
              <div class="w-11 h-11 rounded-xl bg-turquesa/15 flex items-center justify-center text-turquesa" aria-hidden="true"><Brain class="w-6 h-6" /></div>
                <div class="flex-1">
                    <p class="font-semibold">{{ $t('PracticeView.memorama') }}</p>
                    <p class="text-xs text-gray-400">{{ $t('PracticeView.volteaCartasYUne') }}</p>
                </div>
                <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
            </router-link>

            <MistakesCard :count="mistakesCount" :reward="tianquiz?.errorsReward ?? 3" :to="{ path: '/app/repaso-errores', query: { desde: 'practica' } }" />

            <router-link to="/app/practica/diccionario" class="bg-gray-800 rounded-lg flex items-center gap-3 p-4" data-tl-sound="card">
                <div class="w-11 h-11 rounded-xl bg-azul-maya/15 flex items-center justify-center text-azul-maya" aria-hidden="true"><BookA class="w-6 h-6" /></div>
                <div class="flex-1">
                    <p class="font-semibold">{{ $t('PracticeView.diccionario') }}</p>
                    <p class="text-xs text-gray-400">{{ $t('PracticeView.diccionarioDesc') }}</p>
                </div>
                <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
            </router-link>

            <!-- Próximamente -->
            <div v-for="soon in coming" :key="soon.key" class="bg-gray-800 rounded-lg flex items-center gap-3 p-4 opacity-50" aria-disabled="true">
                <div class="w-11 h-11 rounded-xl flex items-center justify-center" :class="soon.box" aria-hidden="true"><component :is="soon.icon" class="w-6 h-6" /></div>
                <div class="flex-1">
                    <p class="font-semibold">{{ $t(`PracticeView.${soon.key}`) }}</p>
                    <p class="text-xs text-gray-400">{{ $t(`PracticeView.${soon.key}Desc`) }}</p>
                </div>
                <span class="text-[10px] font-bold uppercase tracking-wide text-gray-400 border border-line rounded px-1.5 py-0.5">{{ $t('PracticeView.proximamente') }}</span>
            </div>
        </main>
    </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { Brain, BookA, BookOpen, Ear } from 'lucide-vue-next'
import Header from '../../components/layout/vHeader.vue'
import MistakesCard from '../../components/tianquiz/MistakesCard.vue'
import { mistakesApi } from '../../api/apiClient.js'
import { loadTianquiz, tianquiz } from '../../data/tianquiz/tianquiz.js'

const mistakesCount = ref(0)
const coming = [
    { key: 'cuentos', icon: BookOpen, box: 'bg-cempasuchil/15 text-cempasuchil' },
    { key: 'sonidos', icon: Ear, box: 'bg-azul-maya/15 text-azul-maya' },
]

onMounted(() => {
    mistakesApi.list().then((l) => { mistakesCount.value = Array.isArray(l) ? l.length : 0 }).catch(() => {})
    loadTianquiz().catch(() => {})
})
</script>
