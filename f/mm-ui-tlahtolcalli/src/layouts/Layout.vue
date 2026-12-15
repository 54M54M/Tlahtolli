<template>
    <!-- Páginas solas: enlace del correo (con o sin sesión) y elegir usuario -->
    <div v-if="route.meta.public || route.meta.standalone" class="min-h-screen bg-surface-0">
        <router-view />
    </div>

    <div v-else-if="authStore.isAuthenticated" class="flex flex-col max-h-screen bg-surface-0 text-white">
        <!-- Loading global mientras se inicializa el idioma -->
        <div v-if="!authStore.isLanguageReady && !isLanguageSelectionRoute"
            class="fixed inset-0 flex items-center justify-center bg-surface-0 z-50">
            <div class="text-center">
                <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-white mx-auto mb-4"></div>
                <p>{{ $t('Layout.cargandoTuIdioma') }}</p>
            </div>
        </div>

        <div v-else class="flex flex-1">
            <!-- Desktop Sidebar (hidden en mobile, language selection y lesson) -->
            <DesktopAside v-if="!isLanguageSelectionRoute && !isLessonRoute"
                class="hidden md:block border-r border-line/90 fixed h-full z-20 w-60 bg-surface-0 shadow-none" />

            <!-- Main Content Area -->
            <!-- Móvil y tablet: 50 px deja 16 px entre la parte baja de las letras del título del encabezado y la
                 primera tarjeta, igual que el margen lateral (px-4, a todo lo ancho hasta md). Lección y elegir
                 idioma conservan su espacio (pt-16). -->
            <main class="flex-grow pb-20 md:pt-8 md:pb-4 mb-2 relative z-10 w-full" :class="{
                'pt-16': isLanguageSelectionRoute || isLessonRoute,
                'pt-[50px]': !isLanguageSelectionRoute && !isLessonRoute,
                'md:ml-0 lg:mr-0': isLanguageSelectionRoute || isLessonRoute,
                'md:ml-60 lg:mr-96': !isLanguageSelectionRoute && !isLessonRoute
            }">
                <div class="w-full px-4 mx-auto md:max-w-xl">
                    <!-- viewEpoch cambia al volver la conexión si a la vista le faltaban datos: se vuelve a montar -->
                    <router-view :key="viewEpoch" />
                </div>
            </main>

            <!-- Progress Sidebar (hidden en mobile, language selection y lesson) -->
            <DesktopProgressAside v-if="!isLanguageSelectionRoute && !isLessonRoute && authStore.isLanguageReady"
                :class="asideClasses" />
        </div>

        <!-- Aviso de correo sin verificar (modal, se monta en <body>) -->
        <!-- Invitación al recordatorio diario (una vez, antes del aviso de correo) -->
        <NotificationsPrompt />
        <VerifyEmailModal />

        <!-- Mobile Navigation (hidden en desktop, language selection y lesson) -->
        <MobileNav v-if="!isLanguageSelectionRoute && !isLessonRoute && authStore.isLanguageReady"
            class="fixed bottom-0 w-full z-30 md:hidden border-t border-gray-700 bg-surface-0" />
    </div>

    <!-- Mostrar solo el router-view cuando no está autenticado -->
    <div v-else class="min-h-screen bg-surface-0">
        <router-view />
    </div>
</template>

<script>
import DesktopAside from '../components/layout/DesktopAside.vue'
import { lessonMode } from '../data/app/layoutMode.js'
import DesktopProgressAside from '../components/progress/ProgressAside.vue'
import MobileNav from '../components/layout/MobileNav.vue'
import VerifyEmailModal from '../components/account/VerifyEmailModal.vue'
import NotificationsPrompt from '../components/layout/NotificationsPrompt.vue'
import { useAuthStore } from '../stores/auth'
import { viewEpoch } from '../offline/status.js'
import { computed, ref, onMounted, onUnmounted } from 'vue'
import { useRoute } from 'vue-router'

export default {
    name: 'Layout',

    components: {
        DesktopAside,
        MobileNav,
        DesktopProgressAside,
        VerifyEmailModal,
        NotificationsPrompt
    },
    setup() {
        const authStore = useAuthStore()
        const route = useRoute()
        const screenHeight = ref(0)

        // Computed property para verificar si estamos en la ruta de selección de idioma
        const isLanguageSelectionRoute = computed(() => {
            return route.name === 'LanguageSelection'
        })

        // Computed property para verificar si estamos en una lección o nivel rápido
        const isLessonRoute = computed(() => {
            return lessonMode.value ||
                route.name === 'Leccion' ||
                route.name === 'NivelRapido' ||
                route.name === 'Bienvenida' ||
                // Repaso rápido: pantalla completa como las lecciones; memorama y repaso de errores lo piden con lessonMode
                route.name === 'RepasoRapido' ||

                route.path.includes('/leccion/') ||
                route.path.includes('/nivel-rapido/')
        })

        // ============================================================================

        const asideClasses = computed(() => {
            // lg:flex (no lg:block): el aside es flex columna; con block la lista crece con el contenido y no hay scroll
            const base = 'hidden lg:flex border-l border-gray-700 fixed z-20 right-0 w-96 bg-surface-0'

            if (screenHeight.value >= 700) {
                return `${base} h-screen lg:top-0 lg:translate-y-0 lg:pt-4`
            } else {
                return `${base} h-full`
            }
        })

        const updateHeight = () => {
            screenHeight.value = window.innerHeight
        }

        onMounted(() => {
            updateHeight()
            window.addEventListener('resize', updateHeight)

            // Inicializar el store si no está inicializado
            if (!authStore.isInitialized) {
                authStore.initialize()
            }
        })

        onUnmounted(() => {
            window.removeEventListener('resize', updateHeight)
        })

        // ============================================================================

        return {
            authStore,
            route,
            isLanguageSelectionRoute,
            isLessonRoute,
            asideClasses,
            viewEpoch,
            isAuthenticated: computed(() => !!authStore.user)
        }
    }
}
</script>