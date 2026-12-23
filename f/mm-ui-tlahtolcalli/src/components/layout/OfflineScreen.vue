<template>
  <!-- Sin conexión (estado en src/offline/status.js, detección en src/offline/sync.js):
       · Vistas con menú (Inicio, Glosario, Estadísticas, Perfil, perfil de otra persona, Mis cursos…) sin datos
         guardados: la pantalla tapa solo el contenido; el menú (abajo en móvil, a los lados en escritorio) sigue a la
         mano. Reintentar siempre; Volver fuera de las secciones principales.
       · Vistas sin menú (lección, nivel rápido, editar perfil…): pantalla completa con Reintentar / Volver.
       · meta.offline = 'inline' (Agregar amigos): no hay pantalla; la vista avisa en la parte que no cargó.
       · Si la vista ya estaba cargada: solo el aviso pequeño de arriba; se puede seguir (lecciones incluidas).
       · Páginas públicas: barra arriba.
       Todo se quita solo cuando vuelve la conexión. -->
  <Transition name="off">
    <div v-if="showScreen" role="alertdialog" aria-labelledby="off-title"
         :class="keepMenu
           ? 'fixed inset-0 md:left-60 lg:right-96 z-[25] pb-16 md:pb-0'
           : 'fixed inset-0 z-[150]'"
         class="bg-surface-0/95 backdrop-blur-sm flex items-center justify-center px-6">
      <div class="max-w-sm w-full text-center space-y-4">
        <img :src="image" alt="" class="mx-auto h-44 object-contain">
        <h2 id="off-title" class="text-2xl font-bold font-display text-white">
          {{ $t('OfflineScreen.estaPantallaNoEstaDisponible') }}
        </h2>
        <p class="text-gray-400">
          {{ $t('OfflineScreen.pareceQueEstasOfflineRevisa') }}
        </p>
        <p v-if="pendingCount > 0" class="text-sm text-amber-200">
          {{ $t('OfflineScreen.tranquiloTuAvanceEstaGuardado') }}
        </p>
        <button @click="retry" :disabled="checking"
                class="tl-duo w-full bg-turquesa-deep hover:bg-turquesa-deeper disabled:opacity-60 text-white font-bold py-3 rounded-lg">
          {{ checking ? $t('OfflineScreen.comprobando') : $t('OfflineScreen.reintentar') }}
        </button>
        <button v-if="canGoBack" @click="goBack"
                class="w-full text-gray-300 hover:text-white font-semibold py-2">
          {{ $t('OfflineScreen.volver') }}
        </button>
      </div>
    </div>
  </Transition>
  <Transition name="off">
    <div v-if="offline && isAppRoute && !showFullScreen" role="status"
         class="fixed top-1 inset-x-0 z-[150] flex justify-center pointer-events-none">
            <span class="bg-amber-500 text-black text-xs font-semibold rounded-full px-3 py-1 shadow-lg">
                {{ isLessonRoute ? 'SIN CONEXIÓN' : 'SIN CONEXIÓN' }}
            </span>
    </div>
    <div v-else-if="offline && !isAppRoute" role="status"
         class="fixed top-0 inset-x-0 z-[150] bg-amber-500 text-black text-sm font-semibold text-center py-2 px-4">
      {{ $t('OfflineScreen.sinConexionAlgunasPartesNo') }}
    </div>
    <!-- Cambio de base en curso: la app sigue y lo que se guarda se envía al terminar -->
    <div v-else-if="switching && isAppRoute" role="status"
         class="fixed top-1 inset-x-0 z-[150] flex justify-center pointer-events-none">
      <span class="bg-amber-500 text-black text-xs font-semibold rounded-full px-3 py-1 shadow-lg">
        {{ $t('OfflineScreen.enMantenimiento') }}
      </span>
    </div>
    <div v-else-if="switching" role="status"
         class="fixed top-0 inset-x-0 z-[150] bg-amber-500 text-black text-sm font-semibold text-center py-2 px-4">
      {{ $t('OfflineScreen.enMantenimientoAlgunasAcciones') }}
    </div>
  </Transition>
</template>

<script setup>
import { computed, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { toch, TOCH_SIN_CONEXION } from '../../data/app/toch.js'
import { offline, dataMissing, pendingCount, switching } from '../../offline/status.js'
import { retryConnection } from '../../offline/sync.js'

const LESSON_ROUTES = ['Leccion', 'NivelRapido', 'Bienvenida']
// Secciones del menú: la pantalla de "Sin conexión" deja el menú visible
const MENU_ROUTES = ['Inicio', 'Glosario', 'Estadísticas', 'Perfil'] // i18n-ok

const route = useRoute()
const router = useRouter()
const isAppRoute = computed(() => !route.meta.public)
const isLessonRoute = computed(() => LESSON_ROUTES.includes(route.name))
const isMenuRoute = computed(() => MENU_ROUTES.includes(route.name))
// Mismas reglas que Layout.vue para mostrar el menú
const keepMenu = computed(() => !isLessonRoute.value && !route.meta.hideNav && route.name !== 'LanguageSelection'
  && !route.path.includes('/leccion/') && !route.path.includes('/nivel-rapido/'))
const showScreen = computed(() => dataMissing.value && isAppRoute.value && route.meta.offline !== 'inline')
const showFullScreen = computed(() => showScreen.value && !keepMenu.value)
const canGoBack = computed(() => typeof window !== 'undefined' && window.history.length > 1 && !isMenuRoute.value)
const image = toch(TOCH_SIN_CONEXION)
const checking = ref(false)

const retry = async () => {
  checking.value = true
  try {
    await retryConnection()
  } finally {
    checking.value = false
  }
}

const goBack = () => router.back()
</script>

<style scoped>
.off-enter-active, .off-leave-active { transition: opacity .2s; }
.off-enter-from, .off-leave-to { opacity: 0; }
</style>