<template>
  <div class="bg-surface-0 text-white md:pt-4">
    <Header variant="simple" title="Perfil" class="md:hidden pt-6 md:pt-5" />

    <EditProfileModal v-if="showEditModal" @close="showEditModal = false" @updated="onProfileUpdated" />

    <main class="mx-auto pt-0 md:py-2 pb-16 md:pb-20">
      <div class="md:w-full">
        <!-- ✅ CORRECCIÓN: Mostrar solo si userData existe -->
        <div v-if="userData" class="bg-gray-800 rounded-lg p-3 pb-[1px] md:p-4 md:pb-[2px] mb-4">
          <UserProfile :user="userData" />
          <!-- Colaborador y contadores (seguidores) -->
          <div v-if="social" class="space-y-3 pb-3">
            <CollaboratorBadge :items="social.collaborator" />
            <SocialCounts courses-link="/app/perfil/cursos" :courses="social.courses" :following="social.following" :followers="social.followers"
                          @open="openFriends" />
          </div>
        </div>

        <!-- ✅ Mostrar loading mientras se carga -->
        <div v-else class="bg-gray-800 rounded-lg p-4 mb-4 text-center">
          <div class="animate-pulse">Cargando perfil...</div>
        </div>

        <Tab :tabs="[
                    { value: 'achievements', label: 'Logros' },
                    { value: 'friends', label: social?.pendingRequests ? `Amigos (${social.pendingRequests})` : 'Amigos', dot: hasNotice },
                    { value: 'settings', label: 'Ajustes' }
                ]" v-model="currentTab" />

        <!-- logros con progreso (1%-99%) -->
        <div v-if="currentTab === 'achievements'" class="mt-4">
          <!-- Sección de "Mis logros" con grid -->
          <Card class="bg-gray-800 rounded-lg p-3 md:p-4 mb-4">
            <h3 class="font-bold mb-2 md:mb-3 flex items-center gap-2">
              <span>🏆</span>
              Mis logros
            </h3>

            <!-- Loading state -->
            <div v-if="loading" class="text-center py-6">
              <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-white mx-auto"></div>
            </div>

            <!-- Grid adaptable según cantidad de logros -->
            <div v-else-if="achievementsWithProgress.length > 0" class="grid gap-2 md:gap-3" :class="{
                            'grid-cols-1 max-w-xs mx-auto': achievementsWithProgress.length === 1,
                            'grid-cols-2 max-w-md mx-auto': achievementsWithProgress.length === 2,
                            'grid-cols-3 max-w-lg mx-auto': achievementsWithProgress.length === 3,
                            'grid-cols-4': achievementsWithProgress.length >= 4
                        }">
              <div v-for="achievement in achievementsWithProgress" :key="achievement.achievement.id"
                   class="tl-raise aspect-square rounded-lg flex flex-col items-center justify-center p-2 cursor-pointer bg-gray-700/30 hover:bg-gray-700/50 transition-colors"
                   @click="selectedAchievement = achievement" :title="achievement.achievement.requirement">
                <div class="text-2xl mb-1 opacity-30">
                  {{ achievement.achievement.icon }}
                </div>
                <p class="text-[10px] text-center truncate w-full text-gray-500">
                  {{ achievement.achievement.title }}
                </p>
                <!-- Barra de progreso -->
                <div class="w-full mt-1 bg-gray-600 rounded-full h-1">
                  <div class="bg-green-500 h-1 rounded-full transition-all duration-300"
                       :style="{ width: (achievement.progressPercentage ?? achievement.progress?.percentage ?? 0) + '%' }"></div>
                </div>
                <p class="text-[8px] text-gray-400 mt-1">
                  {{ Math.round(achievement.progressPercentage ?? achievement.progress?.percentage ?? 0) }}%
                </p>
              </div>
            </div>

            <!-- Mensaje si no hay logros con progreso -->
            <div v-else-if="!loading" class="text-center py-8 text-gray-500">
              <div class="text-4xl mb-2">⏳</div>
              <p class="text-sm">Completa más lecciones para ver el progreso de logros</p>
              <p class="text-xs mt-1">Los logros aparecerán aquí cuando empieces a progresar</p>
            </div>
          </Card>

          <!-- Logros desbloqueados -->
          <Card class="bg-gray-800 rounded-lg p-3 md:p-4">
            <AchievementsList :achievements="earnedAchievements" :loading="loading" :nested="true" />
          </Card>

        </div>

        <!-- Amigos: siguiendo, seguidores y solicitudes -->
        <div v-if="currentTab === 'friends' && userData" class="mt-4">
          <FriendsCard :username="userData.username" is-me :is-private="social?.isPublic === false" :initial="friendsTab" :key="friendsTab" @changed="loadSocial" />
        </div>

        <div v-if="currentTab === 'settings'" class="mt-4 space-y-4">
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
              <div class="flex justify-between">
                <span class="text-gray-400">Versión de la app</span>
                <router-link to="/novedades" class="font-mono text-sm text-gray-300 hover:text-white">{{ appVersion }}</router-link>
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
      </div>
    </main>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount, watch } from 'vue';
import { onAccountRefresh } from '../data/freshness.js';
import { useRoute, useRouter } from 'vue-router';
import { useAuthStore } from '../stores/auth';
import { VERSION_LABEL as appVersion } from '../version.js';

import Header from '../components/vHeader.vue';
import Card from '../components/Card.vue';
import Tab from '../components/Tab.vue';
import UserProfile from '../components/UserProfile.vue';
import AchievementsList from '../components/AchievementsList.vue';
import SocialCounts from '../components/social/SocialCounts.vue';
import CollaboratorBadge from '../components/social/CollaboratorBadge.vue';
import FriendsCard from '../components/social/FriendsCard.vue';
import { profilesApi } from '../api/apiClient.js';
import { hasNotice, markNoticeSeen, refreshNotice } from '../data/socialNotice.js';

import { getAchievementsWithStatus } from '../data/achievements.js';

// ── Estado ──────────────────────────────────────────────────────────────────
const currentTab = ref('achievements');

// Seguidores, cursos e insignia de colaborador (GET /profiles/me)
const social = ref(null);
const friendsTab = ref('following');
async function loadSocial() {
  try { social.value = await profilesApi.me(); } catch { /* sin conexión: no se muestra */ }
}
function openFriends(tab) {
  friendsTab.value = tab;
  currentTab.value = 'friends';
}
// Al abrir Amigos se da por visto el puntito rojo; al entrar a Perfil se revisa si hay algo nuevo
watch(currentTab, (t) => { if (t === 'friends') markNoticeSeen(); });
refreshNotice();
// /app/perfil?amigos=seguidores|solicitudes (desde un aviso push): abre Amigos en esa pestaña
const route = useRoute();
const FRIENDS_QUERY = { seguidores: 'followers', solicitudes: 'requests', siguiendo: 'following' };
watch(() => route.query.amigos, (q) => { if (FRIENDS_QUERY[q]) openFriends(FRIENDS_QUERY[q]); }, { immediate: true });
const loading = ref(false);
const allAchievements = ref([]);  // [{achievement: {...}, earned: bool, earnedAt: date}]
const selectedAchievement = ref(null);

const authStore = useAuthStore();
const router = useRouter();
// ── Datos del usuario desde el store (ya cargado por auth.initialize) ──────
const userData = computed(() => {
  if (!authStore.user) return null;
  const u = authStore.user;
  return {
    id: u.id,
    name: u.fullName || u.full_name || 'UserDemo',
    username: u.username,
    email: u.email,
    // Nivel y XP del nivel los calcula el back (UserLevelService) con los puntos de los ejercicios
    level: u.userLevel || u.user_level || 1,
    xp: u.totalXp ?? u.xp ?? 0,
    xpInLevel: u.xpInLevel ?? 0,
    xpToNextLevel: u.xpToNextLevel || 1,
    streak: u.streak || 0,
    lastStudyDate: u.lastStudyDate || null,
    studiedToday: !!u.studiedToday,
    joinDate: u.joinDate || u.join_date || '',
  };
});

const currentLanguageName = computed(() => {
  if (!authStore.selectedLanguage) return 'No seleccionado';
  return authStore.currentLanguage?.name || 'Sin idioma';
});

// ── Logros computados desde la API ───────────────────────────────────────────
const earnedAchievements = computed(() =>
    allAchievements.value.filter(a => a.earned)
);

const achievementsWithProgress = computed(() => {
  return allAchievements.value.filter(a => {
    const pct = a.progressPercentage ?? a.progress?.percentage ?? 0;
    return !a.earned && pct > 0 && pct < 100;
  });
});

// ── Carga de datos ───────────────────────────────────────────────────────────
const loadAchievements = async () => {
  if (!authStore.user?.id) return;
  loading.value = true;
  try {
    allAchievements.value = await getAchievementsWithStatus(authStore.selectedLanguage);
  } catch (err) {
    console.error('[ProfileView] loadAchievements:', err);
    allAchievements.value = [];
  } finally {
    loading.value = false;
  }
};

// ── Logout ───────────────────────────────────────────────────────────────────
const logout = () => {
  authStore.logout();
  router.push('/login');
};

// ── Montaje ──────────────────────────────────────────────────────────────────
onMounted(() => {
  loadAchievements();
  loadSocial();
});
// Al volver a la app: logros y seguidores al día (pudieron cambiar en otro dispositivo)
const offRefresh = onAccountRefresh(() => { loadAchievements(); loadSocial(); });
onBeforeUnmount(offRefresh);
</script>