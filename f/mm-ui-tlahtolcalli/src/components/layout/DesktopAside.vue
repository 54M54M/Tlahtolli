<template>
    <aside
        class="hidden md:block md:w-52 bg-surface-0 text-white p-4 border-r border-gray-800 fixed left-0 top-0 h-full">

        <div class="pt-12">
            <div class="mt-auto mb-4">
                <div class="flex items-center space-x-3 p-3 rounded-lg bg-gray-800 mb-4">
                    <UserAvatar :name="authStore.user?.username" :size="40" />
                    <div class="min-w-0">
                        <p class="font-medium">{{ authStore.user?.name }}</p>
                        <p class="text-xs text-gray-400">@{{ authStore.user?.username }}</p>
                    </div>
                </div>
            </div>

            <div class="flex flex-col space-y-6 mt-8">
                <router-link to="/app" class="flex items-center space-x-2 p-2 rounded hover:bg-gray-700"
                    active-class="text-blue-400" exact-active-class="text-blue-500">
                    <div class="w-8 h-8 flex items-center justify-center">
                        <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6" />
                        </svg>
                    </div>
                    <span>{{ $t('DesktopAside.inicio') }}</span>
                </router-link>

                <router-link to="/app/glosario" class="flex items-center space-x-2 p-2 rounded hover:bg-gray-700"
                    active-class="text-blue-400" exact-active-class="text-blue-500">
                    <div class="w-8 h-8 flex items-center justify-center">
                        <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M3 5h12M9 3v2m1.048 9.5A18.022 18.022 0 016.412 9m6.088 9h7M11 21l5-10 5 10M12.751 5C11.783 10.77 8.07 15.61 3 18.129" />
                        </svg>
                    </div>
                    <span>{{ $t('DesktopAside.glosario') }}</span> <!-- actulalizar demas rutas que contengan la palabra diccionario -->
                </router-link>

                <!-- <router-link to="/app/mapa" class="flex items-center space-x-2 p-2 rounded hover:bg-gray-700"
                    active-class="text-blue-400" exact-active-class="text-blue-500">
                    <div class="w-8 h-8 flex items-center justify-center">
                        <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618a1 1 0 00-.553-.894L15 4m0 13V4m0 0L9 7" />
                        </svg>
                    </div>
                    <span>Mapa</span>
                </router-link> -->

                <router-link to="/app/novedades" class="flex items-center space-x-2 p-2 rounded hover:bg-gray-700"
                    active-class="text-blue-400" exact-active-class="text-blue-500">
                    <div class="relative w-8 h-8 flex items-center justify-center">
                        <NoticeDot :show="navDot" position="top-0.5 right-0.5" />
                        <NovedadesIcon />
                    </div>
                    <span>{{ $t('DesktopAside.novedades') }}</span>
                </router-link>

                <router-link to="/app/tabla-semana" class="flex items-center space-x-2 p-2 rounded hover:bg-gray-700"
                    active-class="text-blue-400" exact-active-class="text-blue-500">
                    <div class="w-8 h-8 flex items-center justify-center"><Trophy class="w-5 h-5" /></div>
                    <span>{{ $t('MoreSheet.tablaDeLaSemana') }}</span>
                </router-link>

                <router-link to="/app/practica" class="flex items-center space-x-2 p-2 rounded hover:bg-gray-700"
                    active-class="text-blue-400" exact-active-class="text-blue-500">
                    <div class="w-8 h-8 flex items-center justify-center"><Shapes class="w-5 h-5" /></div>
                    <span>{{ $t('MoreSheet.centroDePractica') }}</span>
                </router-link>

                <router-link to="/app/perfil" class="flex items-center space-x-2 p-2 rounded hover:bg-gray-700"
                    active-class="text-blue-400" exact-active-class="text-blue-500">
                    <div class="w-8 h-8 flex items-center justify-center">
                        <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
                        </svg>
                    </div>
                    <span>{{ $t('DesktopAside.perfil') }}</span>
                </router-link>
            </div>

            <div class="mt-auto mb-4">
                <div class="flex items-center space-x-3 p-3 mb-4">
                </div>
                <button @click="logout"
                    class="w-full flex items-center space-x-2 p-3 rounded-lg bg-error-deep hover:bg-error-deep/90 text-white transition-colors">
                    <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24"
                        stroke="currentColor">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                            d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1" />
                    </svg>
                    <span>{{ $t('DesktopAside.cerrarSesion') }}</span>
                </button>
            </div>
        </div>

    </aside>
</template>

<script>
import UserAvatar from '../ui/UserAvatar.vue'
import { useAuthStore } from '../../stores/auth'
import { useRoute, useRouter } from 'vue-router'
import { computed } from 'vue'
import { VERSION_LABEL } from '../../version.js'
import NoticeDot from '../social/NoticeDot.vue'
import NovedadesIcon from '../social/NovedadesIcon.vue'
import { Shapes, Trophy } from 'lucide-vue-next'
import { hasNotice } from '../../data/social/socialNotice.js'

export default {
    name: 'DesktopAside',
    components: { UserAvatar, NoticeDot, NovedadesIcon, Shapes, Trophy },
    setup() {
        const authStore = useAuthStore()
        const router = useRouter()
        const route = useRoute()
        // En Perfil el puntito se pasa a la pestaña Amigos
        const navDot = computed(() => hasNotice.value && !route.path.startsWith('/app/novedades'))

        const logout = () => {
            authStore.logout()
            router.push('/login')
        }

        return {
            authStore,
            logout,
            navDot,
            version: VERSION_LABEL
        }
    }
}
</script>