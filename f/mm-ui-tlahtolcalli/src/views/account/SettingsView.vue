<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('SettingsView.ajustes')" show-back back-route="/app/perfil" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-24 md:pb-8 w-full md:max-w-xl mx-auto space-y-5">
            <!-- Cuenta -->
            <section>
                <h2 class="text-sm text-gray-400 mb-2 px-1">{{ $t('SettingsView.cuenta') }}</h2>
                <div class="bg-gray-800 rounded-lg overflow-hidden divide-y divide-gray-700">
                    <router-link v-for="r in accountRows" :key="r.to" :to="r.to" class="tl-row">
                        <component :is="r.icon" class="w-5 h-5 text-turquesa shrink-0" aria-hidden="true" />
                        <span class="flex-1 min-w-0">
                            <span class="block">{{ r.title }}</span>
                            <span v-if="r.sub" class="block text-xs text-gray-400 truncate">{{ r.sub }}</span>
                        </span>
                        <ChevronRight class="w-5 h-5 text-gray-500 shrink-0" aria-hidden="true" />
                    </router-link>
                </div>
            </section>

            <!-- App: versión y Buscar actualizaciones (src/pwa.js). Lejos de Cerrar sesión para evitar toques por error. -->
            <section>
                <h2 class="text-sm text-gray-400 mb-2 px-1">{{ $t('SettingsView.app') }}</h2>
                <div class="bg-gray-800 rounded-lg p-4">
                    <div class="flex items-center justify-between gap-3">
                        <router-link to="/novedades" class="min-w-0">
                            <span class="block">{{ $t('SettingsView.version') }}</span>
                            <span class="block font-mono text-sm text-gray-400">{{ appVersion }}</span>
                        </router-link>
                        <button type="button" :disabled="updateBusy" @click="searchUpdates"
                            class="shrink-0 border border-turquesa/60 text-turquesa hover:bg-turquesa/10 disabled:opacity-50 rounded-lg px-3 py-2 text-sm font-semibold">
                            {{ updateBusy ? $t('SettingsView.buscando') : $t('SettingsView.buscarActualizaciones') }}
                        </button>
                    </div>
                    <p v-if="updateMsg" class="mt-2 text-xs text-gray-400" role="status">{{ updateMsg }}</p>
                </div>
            </section>

            <!-- Apoya el proyecto (Ko-fi; no se muestra mientras no haya enlace) -->
            <section v-if="hasSupport()">
                <h2 class="text-sm text-gray-400 mb-2 px-1">{{ $t('SettingsView.apoyaElProyecto') }}</h2>
                <SupportCard />
            </section>

            <!-- Soporte -->
            <section>
                <h2 class="text-sm text-gray-400 mb-2 px-1">{{ $t('SettingsView.soporte') }}</h2>
                <div class="bg-gray-800 rounded-lg overflow-hidden divide-y divide-gray-700">
                    <component :is="r.href ? 'a' : 'router-link'" v-for="r in supportRows" :key="r.title"
                        :to="r.to" :href="r.href" class="tl-row">
                        <component :is="r.icon" class="w-5 h-5 text-turquesa shrink-0" aria-hidden="true" />
                        <span class="flex-1 min-w-0">
                            <span class="block">{{ r.title }}</span>
                            <span v-if="r.sub" class="block text-xs text-gray-400 truncate">{{ r.sub }}</span>
                        </span>
                        <ChevronRight class="w-5 h-5 text-gray-500 shrink-0" aria-hidden="true" />
                    </component>
                </div>
            </section>

            <nav class="flex flex-wrap justify-center gap-x-5 gap-y-2 text-sm text-turquesa" :aria-label="$t('SettingsView.informacion')">
                <router-link to="/novedades" class="hover:underline">{{ $t('SettingsView.queHayDeNuevo') }}</router-link>
                <router-link to="/terminos" class="hover:underline">{{ $t('SettingsView.terminos') }}</router-link>
                <router-link to="/privacidad" class="hover:underline">{{ $t('SettingsView.privacidad') }}</router-link>
            </nav>

            <!-- Cerrar sesión: al final, separado y con confirmación (en escritorio está en el menú lateral) -->
            <div class="pt-6 md:hidden">
                <button type="button" @click="confirmLogout = true"
                    class="w-full border border-error/70 text-error hover:bg-error/10 rounded-lg p-3 font-semibold">
                    {{ $t('SettingsView.cerrarSesion') }}
                </button>
            </div>
        </main>

        <ConfirmDialog :open="confirmLogout" :title="$t('SettingsView.cerrarSesion2')"
            :message="$t('SettingsView.tuAvanceEstaGuardadoEn')"
            :confirm-text="$t('SettingsView.cerrarSesion')" danger @confirm="logout" @cancel="confirmLogout = false" />
    </div>
</template>

<script setup>
// Ajustes (Perfil → engrane): lista de secciones como en Configuración. Cada una abre su propia vista.
import { computed, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ChevronRight, SlidersHorizontal, User, Bell, BookOpen, Lock, CircleHelp, MessageSquare, Heart } from 'lucide-vue-next'
import { useAuthStore } from '../../stores/auth'
import { VERSION_LABEL as appVersion } from '../../version.js'
import { checkForUpdates } from '../../pwa.js'
import Header from '../../components/layout/vHeader.vue'
import ConfirmDialog from '../../components/ui/ConfirmDialog.vue'
import SupportCard from '../../components/app/SupportCard.vue'
import { hasSupport } from '../../data/app/support.js'
import { t as tr } from '../../i18n/index.js'

const authStore = useAuthStore()
const router = useRouter()

const currentLanguageName = computed(() => authStore.currentLanguage?.name || tr('js.SettingsView.sinIdioma'))

const accountRows = computed(() => [
    { to: '/app/perfil/preferencias', icon: SlidersHorizontal, title: tr('js.SettingsView.preferencias'), sub: tr('js.SettingsView.sonidoVibracionAnimacionesYRelieve') },
    { to: '/app/perfil/editar', icon: User, title: tr('js.SettingsView.perfil'), sub: tr('js.SettingsView.nombreUsuarioCorreoYContrasena') },
    { to: '/app/perfil/notificaciones', icon: Bell, title: tr('js.SettingsView.notificaciones'), sub: tr('js.SettingsView.recordatorioDiarioYSeguidores') },
    { to: '/app/perfil/cursos', icon: BookOpen, title: tr('js.SettingsView.cursos'), sub: currentLanguageName.value },
    { to: '/app/perfil/privacidad', icon: Lock, title: tr('js.SettingsView.privacidad'), sub: tr('js.SettingsView.perfilPublicoBloqueadosYTus') },
])

const SUGGEST = 'mailto:contacto.tlahtolcalli@gmail.com?subject=' + encodeURIComponent('[Proponer] Sugerencia para Tlahtolcalli')
const supportRows = [
    { to: '/como-se-usa', icon: CircleHelp, title: tr('js.SettingsView.comoSeUsa') },
    { href: SUGGEST, icon: MessageSquare, title: tr('js.SettingsView.sugerencias'), sub: tr('js.SettingsView.escribenosUnaIdeaOUn') },
    { to: '/creditos', icon: Heart, title: tr('js.SettingsView.creditos'), sub: tr('js.SettingsView.hablantesDeCadaCurso') },
]

// Buscar actualizaciones: si hay versión nueva se aplica sola y la app se recarga
const updateBusy = ref(false)
const updateMsg = ref('')
async function searchUpdates() {
    updateBusy.value = true
    updateMsg.value = ''
    try {
        const r = await checkForUpdates()
        updateMsg.value = {
            updating: 'Actualizando…',
            latest: tr('js.SettingsView.yaTienesLaVersionMas'),
            offline: tr('js.SettingsView.sinConexionIntentaDeNuevo'),
            unsupported: tr('js.SettingsView.esteNavegadorNoPermiteBuscar'),
        }[r] || ''
        if (r === 'updating') return   // la app se recarga
    } catch {
        updateMsg.value = tr('js.SettingsView.noSePudoBuscarIntenta')
    }
    updateBusy.value = false
}

const confirmLogout = ref(false)
const logout = () => {
    confirmLogout.value = false
    authStore.logout()
    router.push('/login')
}
</script>

<style scoped>
.tl-row {
    display: flex;
    align-items: center;
    gap: 0.75rem;
    padding: 0.9rem 1rem;
    transition: background-color 0.15s;
}
.tl-row:hover { background: rgb(55 65 81 / 0.6); }
</style>
