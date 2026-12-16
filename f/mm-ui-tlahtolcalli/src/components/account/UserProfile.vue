<template>
    <div class="flex items-center gap-4 mb-6">
        <div class="relative shrink-0">
            <!-- Tocar el avatar abre el selector de marco -->
            <button type="button" class="block rounded-full" :aria-label="$t('UserProfile.cambiarMarco')" @click="picker = true">
                <UserAvatar :name="user.username" :size="80" />
            </button>
            <Badge
                class="absolute -bottom-1 -right-1 bg-turquesa-deep text-white text-xs font-bold rounded-full w-6 h-6 flex items-center justify-center">
                {{ user.level }}
            </Badge>
        </div>
        <div class="flex-1 min-w-0">
            <h2 class="text-xl font-bold truncate">{{ user.name }}</h2>
            <p class="text-gray-400 text-sm truncate flex items-center gap-2">
                <span class="truncate">@{{ user.username }}</span>
                <PlanBadge :plan="frameOf(user.username)?.plan" :badges="frameOf(user.username)?.badges" />
            </p>
            <FramePicker :open="picker" :username="user.username" @close="picker = false" />

            <!-- Racha: días seguidos con al menos una lección (en cualquier idioma).
                 Color del fuego según los días: gris, normal, rojo (50+), morado (200+), azul (500+) -->
            <p class="mt-1 text-sm flex items-center gap-1" :class="streakTier(user.streak).text">
                <StreakFlame :days="user.streak || 0" size="1.1em" />
              <span v-if="user.streak > 0">
                {{ user.streak }} {{ user.streak === 1 ? $t('UserProfile.dia') : $t('UserProfile.dias') }}
              </span>
              <span v-else-if="user.lastStudyDate">
                {{ $t('UserProfile.hayQueRecuperarTuRacha') }}
              </span>
              <span v-else>
                {{ $t('UserProfile.cuandoEmpezamosTuRacha') }}
              </span>
            </p>

            <!-- Nivel y experiencia: los calcula el back (UserLevelService, XP por nivel tomada de los ejercicios) -->
            <div class="mt-2">
                <div class="flex justify-between text-xs text-gray-400 mb-1">
                    <span>{{ $t('UserProfile.nivel0', [user.level]) }}</span>
                    <span>{{ $t('UserProfile.n01Xp', [user.xpInLevel, user.xpToNextLevel]) }}</span>
                </div>
                <div class="h-1.5 w-full bg-gray-700 rounded-full overflow-hidden" role="progressbar"
                    :aria-valuenow="user.xpInLevel" aria-valuemin="0" :aria-valuemax="user.xpToNextLevel"
                    :aria-label="$t('UserProfile.nivel01De2', [user.level, user.xpInLevel, user.xpToNextLevel])">
                    <div class="h-full rounded-full bg-turquesa transition-all duration-500"
                        :style="{ width: `${progress}%` }"></div>
                </div>
            </div>
        </div>
    </div>
</template>

<script setup>
import { computed, ref } from 'vue';
import PlanBadge from '../ui/PlanBadge.vue';
import FramePicker from './FramePicker.vue';
import { frameOf } from '../../data/account/frames.js';
import Badge from '../ui/Badge.vue';
import UserAvatar from '../ui/UserAvatar.vue';
import StreakFlame from '../streak/StreakFlame.vue';
import { streakTier } from '../../data/learning/streak.js';

const props = defineProps({
    user: {
        type: Object,
        required: true
    }
});

const picker = ref(false);

const progress = computed(() => {
    const total = props.user.xpToNextLevel || 1;
    return Math.min(100, Math.round(((props.user.xpInLevel || 0) / total) * 100));
});
</script>
