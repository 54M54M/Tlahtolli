<template>
    <!-- 404: ruta que no existe (Netlify sirve la app para cualquier URL y Vue Router cae aquí). Ocupa toda la pantalla. -->
    <main class="min-h-[100dvh] w-full bg-surface-3 text-gray-100 font-sans select-text px-6 py-12
        flex items-center justify-center">
        <div class="max-w-4xl w-full flex flex-col md:flex-row items-center gap-8 md:gap-14">
            <!-- Toch, el conejo de la app, molesto porque la página no existe -->
            <img :src="toch" :alt="$t('NotFoundView.tochElConejoDeTlahtolcalli')" width="347" height="361"
                class="w-44 md:w-64 shrink-0 select-none" draggable="false">
            <div class="text-center md:text-left">
                <p class="text-sm font-semibold tracking-widest text-turquesa uppercase mb-3">{{ $t('NotFoundView.error404') }}</p>
                <h1 class="text-4xl md:text-5xl font-bold mb-4">{{ $t('NotFoundView.estaPaginaNoExiste') }}</h1>
                <p class="text-gray-300 text-lg leading-relaxed mb-8">
                    {{ $t('NotFoundView.puedeQueElEnlaceEste') }} <router-link :to="home" class="lnk">{{ $t('NotFoundView.tlahtolcalli') }}</router-link>
                    {{ $t('NotFoundView.oSiguenosEn') }} <a :href="X_URL" target="_blank" rel="noopener me" class="lnk">{{ $t('NotFoundView.xTwitter') }}</a>
                    {{ $t('NotFoundView.paraConocerLasNovedades') }}
                </p>
                <div class="flex flex-col sm:flex-row gap-3 justify-center md:justify-start">
                    <router-link :to="home"
                        class="px-6 py-3 rounded-xl bg-turquesa-deep hover:bg-turquesa-deeper font-semibold text-center">
                        {{ authStore.user ? $t('NotFoundView.volverALaApp') : $t('NotFoundView.irAlInicio') }}
                    </router-link>
                    <router-link to="/como-se-usa"
                        class="px-6 py-3 rounded-xl border border-line hover:bg-surface-2 font-semibold text-center">
                        {{ $t('NotFoundView.comoSeUsa') }}
                    </router-link>
                </div>
            </div>
        </div>
    </main>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import toch from '../../assets/exercises/toch/10.webp'

const X_URL = 'https://x.com/tlahtolcalli'
const route = useRoute()
const authStore = useAuthStore()
const path = computed(() => route.fullPath)
const home = computed(() => (authStore.user ? '/app' : '/'))

// Que los buscadores no indexen la URL inexistente (Netlify responde 200 por ser una SPA)
let robots = null
onMounted(() => {
    robots = document.createElement('meta')
    robots.name = 'robots'
    robots.content = 'noindex'
    document.head.appendChild(robots)
})
onBeforeUnmount(() => robots?.remove())
</script>

<style scoped>
.lnk { color: rgb(var(--turquesa)); font-weight: 600; }
.lnk:hover { text-decoration: underline; }
</style>
