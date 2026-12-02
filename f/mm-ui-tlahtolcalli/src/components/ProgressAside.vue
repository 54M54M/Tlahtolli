<template>
  <aside class="md:w-[380px] bg-surface-0 text-white p-4 fixed right-0 top-0 h-full overflow-hidden flex flex-col">
    <!-- min-h-0: sin esto el flex crece con el contenido y en escritorio no hay scroll -->
    <div class="flex-1 min-h-0 overflow-y-auto overscroll-contain scrollbar-hide md:mt-[-53px]">
      <div class="h-12"></div>

      <!-- Loading -->
      <div v-if="!isLanguageReady" class="mb-4 p-4 bg-gray-800 rounded-lg shadow-md">
        <div class="animate-pulse">
          <div class="h-4 bg-gray-700 rounded w-1/2 mb-3"></div>
          <div class="flex items-center gap-3 p-2">
            <div class="w-8 h-8 rounded-full bg-gray-700"></div>
            <div class="flex-1">
              <div class="h-4 bg-gray-700 rounded w-3/4 mb-2"></div>
              <div class="h-3 bg-gray-700 rounded w-1/2"></div>
            </div>
          </div>
        </div>
      </div>

      <!-- Badge de idioma -->
      <div v-else class="mb-4 p-4 bg-gray-800 rounded-lg shadow-md">
        <div class="flex items-center justify-between mb-3">
          <div class="flex items-center gap-2">
            <div class="w-3 h-3 rounded-full" :style="{ backgroundColor: selectedLanguageData.color }">
            </div>
            <span class="text-sm font-semibold">Idioma activo</span>
          </div>
        </div>
        <div class="flex items-center gap-3 p-2 rounded"
             :style="{ backgroundColor: selectedLanguageData.colorSoft }">
          <div class="w-8 h-8 rounded-full flex items-center justify-center text-white font-bold text-sm"
               :style="{ backgroundColor: selectedLanguageData.color }">
            {{ selectedLanguageData.flag }}
          </div>
          <div>
            <p class="font-semibold text-sm" :style="{ color: selectedLanguageData.color }">
              {{ selectedLanguageData.name }}
            </p>
            <p class="text-xs text-gray-300">{{ selectedLanguageData.nativeName }}</p>
          </div>
        </div>
      </div>

      <!-- Racha: fuego, semana, reto y récord (gris si hoy falta estudiar) -->
      <StreakCard :user="authStore.user" :best-streak="rawStats?.bestStreak || 0" />

      <!-- Estadísticas -->
      <div class="md:pt-[1px] rounded-lg">
        <LearningStats :stats="stats" />
        <br class="md:hidden">
        <DialectProgress class="md:mt-4 -mt-1" :dialects="languageProgress" />
      </div>

      <div class="h-4"></div>
    </div>
  </aside>
</template>

<script>
import { languageColor } from '../utils/palette.js'
import { computed, ref, onMounted, onBeforeUnmount, watch } from 'vue'
import { onAccountRefresh } from '../data/freshness.js'
import { useAuthStore } from '../stores/auth.js'
import { getStatsByLanguage } from '../data/stats.js'
import LearningStats from './LearningStats.vue'
import DialectProgress from './DialectProgress.vue'
import StreakCard from './StreakCard.vue'

export default {
  name: 'ProgressAside',
  components: { LearningStats, DialectProgress, StreakCard },
  setup() {
    const authStore = useAuthStore()
    const rawStats = ref(null)

    const isLanguageReady = computed(() =>
        authStore.isLanguageReady && !!authStore.selectedLanguage)

    const selectedLanguageData = computed(() => {
      if (!authStore.selectedLanguage) {
        return { color: languageColor(null), colorSoft: languageColor(null, 0.125), name: 'Selecciona un idioma', nativeName: '', flag: '🌐' }
      }

      // Idioma desde la BD (guardado en el store al elegirlo)
      const lang = authStore.currentLanguage
      const src = authStore.selectedLangObj || authStore.selectedLanguage
      return {
        color: languageColor(src),
        colorSoft: languageColor(src, 0.125),
        name: lang?.name || authStore.selectedLanguage,
        nativeName: lang?.nativeName || '',
        flag: lang?.flag || '🌐',
      }
    })

    const stats = computed(() => {
      const s = rawStats.value
      // Ordenadas por pareja para que se lean juntas; "hint" aclara qué cuenta cada una.
      return [
        { label: 'Palabras aprendidas', value: s?.wordsLearned || 0 },
        { label: 'Lecciones completadas', value: s?.lessonsDone || 0 },
        { label: 'Lecciones perfectas', value: s?.perfectLess || 0 },
        // La racha tiene su propia tarjeta (StreakCard); aquí, los días estudiados en este idioma
        { label: 'Días estudiados', value: s?.daysStudied || 0 },
      ]
    })

    const languageProgress = computed(() => {
      const lang = selectedLanguageData.value
      const done = rawStats.value?.lessonsDone || 0
      return [{
        id: authStore.selectedLanguage,
        name: lang.name,
        progress: Math.min(100, (done / 36) * 100),
        color: lang.color,
      }]
    })

    const loadStats = async () => {
      if (!authStore.user || !authStore.selectedLangId) return
      try {
        rawStats.value = await getStatsByLanguage(authStore.selectedLangId, { optional: true })
      } catch (err) {
        console.warn('[ProgressAside] loadStats:', err.message)
      }
    }

    onMounted(loadStats)
    watch(() => authStore.selectedLangId, loadStats)
    // Al volver a la app se piden de nuevo (otro dispositivo pudo cambiarlas)
    const offRefresh = onAccountRefresh(loadStats)
    onBeforeUnmount(offRefresh)

    return {
      isLanguageReady, selectedLanguageData, stats, languageProgress, authStore, rawStats,
    }
  },
}
</script>

<style scoped>
/* Móvil: sin barra (se desliza con el dedo). Escritorio: barra delgada para usar con el mouse. */
@media (max-width: 1023px) {
  .scrollbar-hide::-webkit-scrollbar { display: none; }
  .scrollbar-hide { -ms-overflow-style: none; scrollbar-width: none; }
}
@media (min-width: 1024px) {
  .scrollbar-hide { scrollbar-width: thin; scrollbar-color: rgb(75 85 99) transparent; }
  .scrollbar-hide::-webkit-scrollbar { width: 6px; }
  .scrollbar-hide::-webkit-scrollbar-thumb { background: rgb(75 85 99); border-radius: 9999px; }
}
</style>