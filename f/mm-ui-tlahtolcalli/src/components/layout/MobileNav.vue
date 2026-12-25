<template>
    <nav v-if="!$route.meta.hideNav" class="md:hidden bg-gray-800 text-white fixed bottom-0 left-0 right-0">
        <div ref="bar" class="fixed bottom-0 inset-x-0 bg-surface-0 border-t border-gray-700 py-3">
            <div class="container mx-auto flex items-center">
                <router-link to="/app" class="flex-1 min-w-0 flex flex-col items-center group" active-class="text-blue-400"
                    exact-active-class="text-blue-500">
                    <div
                        class="w-8 h-8 flex items-center justify-center transition-colors duration-200 group-hover:text-amber-500">
                        <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6" />
                        </svg>
                    </div>
                    <span class="text-xs mt-1 transition-colors duration-200 group-hover:text-blue-400">{{ $t('MobileNav.inicio') }}</span>
                </router-link>

                <router-link to="/app/glosario" class="flex-1 min-w-0 flex flex-col items-center group" active-class="text-blue-400"
                    exact-active-class="text-blue-500">
                    <div
                        class="w-8 h-8 flex items-center justify-center transition-colors duration-200 group-hover:text-amber-500">
                        <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M3 5h12M9 3v2m1.048 9.5A18.022 18.022 0 016.412 9m6.088 9h7M11 21l5-10 5 10M12.751 5C11.783 10.77 8.07 15.61 3 18.129" />
                        </svg>
                    </div>
                    <span class="text-xs mt-1 transition-colors duration-200 group-hover:text-blue-400">{{ $t('MobileNav.glosario') }}</span>
                </router-link>

                <!-- «Más»: hoja con Novedades y Centro de práctica (MoreSheet) -->
                <button type="button" class="flex-1 min-w-0 flex flex-col items-center group" :class="{ 'text-blue-400': inMore }" @click="toggleMore">
                    <div class="relative w-8 h-8 flex items-center justify-center transition-colors duration-200 group-hover:text-amber-500">
                        <NoticeDot :show="navDot" position="top-0.5 right-0.5" />
                        <Ellipsis class="w-5 h-5" />
                    </div>
                    <span class="text-xs mt-1 transition-colors duration-200 group-hover:text-blue-400">{{ $t('MoreSheet.mas') }}</span>
                </button>

                <router-link to="/app/estadisticas" class="flex-1 min-w-0 flex flex-col items-center group" active-class="text-blue-400"
                    exact-active-class="text-blue-500">
                    <div
                        class="w-8 h-8 flex items-center justify-center transition-colors duration-200 group-hover:text-amber-500">
                        <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />
                        </svg>
                    </div>
                    <span
                        class="text-xs mt-1 transition-colors duration-200 group-hover:text-blue-400">{{ $t('MobileNav.estadisticas') }}</span>
                </router-link>

                <router-link to="/app/perfil" class="flex-1 min-w-0 flex flex-col items-center group" active-class="text-blue-400"
                    exact-active-class="text-blue-500">
                    <div
                        class="w-8 h-8 flex items-center justify-center transition-colors duration-200 group-hover:text-amber-500">
                        <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
                        </svg>
                    </div>
                    <span class="text-xs mt-1 transition-colors duration-200 group-hover:text-blue-400">{{ $t('MobileNav.perfil') }}</span>
                </router-link>

                <!-- <button @click="logout" class="flex flex-col items-center group" exact-active-class="text-blue-500">

                    <div class="w-8 h-8 flex items-center justify-center text-error group-hover:text-error">
                        <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24"
                            stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1" />
                        </svg>
                    </div>
                    <span class="text-xs mt-1 text-error group-hover:text-error">Salir</span>

                </button> -->

            </div>
        </div>
        <MoreSheet :show="moreOpen" :dot="navDot" :offset="barHeight" @close="moreOpen = false" />
    </nav>
</template>

<script>
import { useAuthStore } from '../../stores/auth'
import { useRoute, useRouter } from 'vue-router'
import { computed, ref, watch } from 'vue'
import { Ellipsis } from 'lucide-vue-next'
import MoreSheet from './MoreSheet.vue'
import NoticeDot from '../social/NoticeDot.vue'
import { hasNotice } from '../../data/social/socialNotice.js'

export default {
    name: 'MobileNav',
    components: { NoticeDot, Ellipsis, MoreSheet },
    setup() {
        const authStore = useAuthStore()
        const router = useRouter()
        const route = useRoute()
        // Puntito rojo en Novedades (solicitudes, seguidores, invitaciones a racha, choques); dentro de la vista ya no
        const navDot = computed(() => hasNotice.value && !route.path.startsWith('/app/novedades'))

        const moreOpen = ref(false)
        const bar = ref(null)
        const barHeight = ref(0)
        // El botón abre y cierra la hoja; se mide la barra al abrir (cambia con el área segura del teléfono)
        const toggleMore = () => {
            barHeight.value = bar.value?.offsetHeight ?? 0
            moreOpen.value = !moreOpen.value
        }
        // Al cambiar de vista desde la barra, la hoja se cierra
        watch(() => route.path, () => { moreOpen.value = false })
        // «Más» se marca activo en las vistas a las que lleva
        const inMore = computed(() => ['/app/novedades', '/app/tabla-semana', '/app/practica'].some((p) => route.path.startsWith(p)))

        const logout = () => {
            authStore.logout()
            router.push('/login')
        }

        return {
            logout,
            navDot,
            moreOpen,
            inMore,
            bar,
            barHeight,
            toggleMore
        }
    }
}
</script>