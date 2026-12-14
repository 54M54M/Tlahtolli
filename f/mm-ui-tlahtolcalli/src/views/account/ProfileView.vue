<template>
  <div class="bg-surface-0 text-white md:pt-4">
    <Header variant="simple" :title="$t('ProfileView.perfil')" class="md:hidden pt-6 md:pt-5" />

    <EditProfileModal v-if="showEditModal" @close="showEditModal = false" @updated="onProfileUpdated" />

    <main class="mx-auto pt-0 md:py-2 pb-16 md:pb-20">
      <div class="md:w-full">
        <!-- ✅ CORRECCIÓN: Mostrar solo si userData existe -->
        <div v-if="userData" class="relative bg-gray-800 rounded-lg p-3 pb-[1px] md:p-4 md:pb-[2px] mb-4">
          <!-- Ajustes (SettingsView): preferencias, créditos, cuenta, actualizaciones y cerrar sesión -->
          <router-link to="/app/perfil/ajustes" :aria-label="$t('ProfileView.ajustes')" :title="$t('ProfileView.ajustes')"
                       class="absolute top-2 right-2 md:top-3 md:right-3 p-2 rounded-lg text-gray-400 hover:text-white hover:bg-gray-700/60 transition-colors">
            <SettingsIcon class="w-5 h-5" aria-hidden="true" />
          </router-link>
          <UserProfile :user="userData" class="pr-9" />
          <!-- Colaborador y contadores (seguidores) -->
          <div v-if="social" class="space-y-3 pb-3">
            <CollaboratorBadge :items="social.collaborator" />
            <SocialCounts courses-link="/app/perfil/cursos" :courses="social.courses" :following="social.following" :followers="social.followers"
                          @open="openFriends" />
          </div>
        </div>

        <!-- ✅ Mostrar loading mientras se carga -->
        <div v-else class="bg-gray-800 rounded-lg p-4 mb-4 text-center">
          <div class="animate-pulse">{{ $t('ProfileView.cargandoPerfil') }}</div>
        </div>

        <Tab :tabs="[
                    { value: 'achievements', label: $t('ProfileView.logros') },
                    { value: 'friends', label: social?.pendingRequests ? $t('ProfileView.amigos0', [social.pendingRequests]) : $t('ProfileView.amigos') }
                ]" v-model="currentTab" />

        <!-- logros con progreso (1%-99%) -->
        <div v-if="currentTab === 'achievements'" class="mt-4">
          <!-- Sección de "Mis logros" con grid -->
          <Card class="bg-gray-800 rounded-lg p-3 md:p-4 mb-4">
            <h3 class="font-bold mb-2 md:mb-3 flex items-center gap-2">
              <span>🏆</span>
              {{ $t('ProfileView.misLogros') }}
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
              <p class="text-sm">{{ $t('ProfileView.completaMasLeccionesParaVer') }}</p>
              <p class="text-xs mt-1">{{ $t('ProfileView.losLogrosApareceranAquiCuando') }}</p>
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

      </div>
    </main>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount, watch } from 'vue';
import { onAccountRefresh } from '../../data/account/freshness.js';
import { useRoute } from 'vue-router';
import { useAuthStore } from '../../stores/auth';
import { Settings as SettingsIcon } from 'lucide-vue-next';

import Header from '../../components/layout/vHeader.vue';
import Card from '../../components/ui/Card.vue';
import Tab from '../../components/ui/Tab.vue';
import UserProfile from '../../components/account/UserProfile.vue';
import AchievementsList from '../../components/progress/AchievementsList.vue';
import SocialCounts from '../../components/social/SocialCounts.vue';
import CollaboratorBadge from '../../components/social/CollaboratorBadge.vue';
import FriendsCard from '../../components/social/FriendsCard.vue';
import { profilesApi } from '../../api/apiClient.js';
import { markNoticeSeen, refreshNotice } from '../../data/social/socialNotice.js';

import { getAchievementsWithStatus } from '../../data/learning/achievements.js';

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


// ── Montaje ──────────────────────────────────────────────────────────────────
onMounted(() => {
  loadAchievements();
  loadSocial();
});
// Al volver a la app: logros y seguidores al día (pudieron cambiar en otro dispositivo)
const offRefresh = onAccountRefresh(() => { loadAchievements(); loadSocial(); });
onBeforeUnmount(offRefresh);
</script>