<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" title="Ajustes" show-back back-route="/app/perfil" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-20 md:pb-8 w-full md:max-w-xl mx-auto">
            <div class="space-y-4">
              <!-- Preferencias de aprendizaje en su propia vista (PreferencesView) -->
              <router-link to="/app/perfil/preferencias"
                           class="flex items-center justify-between gap-3 bg-gray-800 hover:bg-gray-700/70 rounded-lg p-4 transition-colors">
                <span class="min-w-0">
                  <span class="block font-bold">Preferencias de aprendizaje</span>
                  <span class="block text-xs text-gray-400">Relieve, recordatorio diario y privacidad del perfil</span>
                </span>
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5 text-gray-400 shrink-0" fill="none" viewBox="0 0 24 24"
                     stroke="currentColor" aria-hidden="true">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                </svg>
              </router-link>

              <!-- Quiénes dieron el material de cada lengua -->
              <router-link to="/creditos"
                           class="mt-3 flex items-center justify-between gap-3 bg-gray-800 hover:bg-gray-700/70 rounded-lg p-4 transition-colors">
                <span class="min-w-0">
                  <span class="block font-bold">Créditos</span>
                  <span class="block text-xs text-gray-400">Hablantes que dieron y revisaron cada curso</span>
                </span>
                <svg xmlns="http://www.w3.org/2000/svg" class="w-5 h-5 text-gray-400 shrink-0" fill="none" viewBox="0 0 24 24"
                     stroke="currentColor" aria-hidden="true">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                </svg>
              </router-link>

              <!-- Versión y Buscar actualizaciones (src/pwa.js): si hay versión nueva se aplica y la app se recarga -->
              <Card class="bg-gray-800 rounded-lg p-4">
                <h3 class="font-bold mb-3">Actualizaciones</h3>
                <div class="flex justify-between">
                  <span class="text-gray-400">Versión de la app</span>
                  <router-link to="/novedades" class="font-mono text-sm text-gray-300 hover:text-white">{{ appVersion }}</router-link>
                </div>
                <button type="button" :disabled="updateBusy" @click="searchUpdates"
                        class="w-full mt-4 border border-turquesa/60 text-turquesa hover:bg-turquesa/10 disabled:opacity-50 rounded p-2 font-semibold">
                  {{ updateBusy ? 'Buscando…' : 'Buscar actualizaciones' }}
                </button>
                <p v-if="updateMsg" class="mt-2 text-xs text-gray-400 text-center" role="status">{{ updateMsg }}</p>
              </Card>

              <Card class="bg-gray-800 rounded-lg p-4">
                <h3 class="font-bold mb-3">Información de la cuenta</h3>
                <div class="space-y-2">
                  <div class="flex justify-between">
                    <span class="text-gray-400">Usuario</span>
                    <span>{{ userData?.username }}</span>
                  </div>
                  <div class="flex justify-between">
                    <span class="text-gray-400">Miembro desde</span>
                    <span class="truncate">{{ userData?.joinDate }}</span>
                  </div>
                  <div class="flex justify-between">
                    <span class="text-gray-400">Idioma actual</span>
                    <span>{{ currentLanguageName }}</span>
                  </div>
                </div>
                <div class="mt-4 space-y-2">
                  <button @click="router.push('/app/perfil/editar')"
                          class="w-full bg-gray-700 border-gray-600 hover:bg-gray-600 rounded p-2">
                    Editar perfil
                  </button>
                  <!--button
                      class="w-full bg-gray-700 border-gray-600 hover:bg-gray-600 rounded p-2 cursor-no-drop">
                    Cambiar contraseña
                  </button-->

                  <button @click="logout" class="w-full bg-error-deep hover:bg-error-deep/90 rounded p-2 md:hidden">
                    Cerrar sesión
                  </button>
                </div>
              </Card>
            </div>
        </main>
    </div>
</template>

<script setup>
// Ajustes (Perfil → engrane): preferencias, créditos, información de la cuenta, buscar actualizaciones y cerrar sesión
import { computed, ref } from 'vue';
import { useRouter } from 'vue-router';
import { useAuthStore } from '../stores/auth';
import { VERSION_LABEL as appVersion } from '../version.js';
import { checkForUpdates } from '../pwa.js';
import Header from '../components/vHeader.vue';
import Card from '../components/Card.vue';

const authStore = useAuthStore();
const router = useRouter();

const userData = computed(() => {
  const u = authStore.user;
  if (!u) return null;
  return { username: u.username, joinDate: u.joinDate || u.join_date || '' };
});

const currentLanguageName = computed(() => {
  if (!authStore.selectedLanguage) return 'No seleccionado';
  return authStore.currentLanguage?.name || 'Sin idioma';
});

// Buscar actualizaciones: si hay versión nueva se aplica sola y la app se recarga
const updateBusy = ref(false);
const updateMsg = ref('');
async function searchUpdates() {
  updateBusy.value = true;
  updateMsg.value = '';
  try {
    const r = await checkForUpdates();
    updateMsg.value = {
      updating: 'Actualizando…',
      latest: 'Ya tienes la versión más reciente.',
      offline: 'Sin conexión. Intenta de nuevo con internet.',
      unsupported: 'Este navegador no permite buscar actualizaciones; recarga la página.',
    }[r] || '';
    if (r === 'updating') return;   // la app se recarga
  } catch {
    updateMsg.value = 'No se pudo buscar. Intenta de nuevo.';
  }
  updateBusy.value = false;
}

const logout = () => {
  authStore.logout();
  router.push('/login');
};
</script>
