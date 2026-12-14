<template>
    <Card class="bg-gray-800 rounded-lg p-4 shadow-md">
        <h3 class="font-bold mb-3">{{ $t('LearningStats.estadisticasDeAprendizaje') }}</h3>
        <div class="grid grid-cols-2 gap-3">
            <Card v-for="stat in stats" :key="stat.label" class="bg-gray-700 rounded-lg p-3">
                <div class="flex items-center justify-center space-x-1">
                    <p class="text-xl font-bold text-center"
                        :class="getNumberColor(stat.label, getStatValue(stat.value))">
                        {{ getStatValue(stat.value) }}
                    </p>
                    <!-- Racha: fuego de color según los días (gris, normal, rojo, morado, azul) -->
                    <StreakFlame v-if="isStreak(stat.label)" :days="Number(getStatValue(stat.value)) || 0" :size="15" />
                    <span v-else-if="showStreakEmoji(stat.label, getStatValue(stat.value))" class="text-[14px]">
                        {{ getStreakEmoji(stat.label, getStatValue(stat.value)) }}
                    </span>
                </div>
                <p class="text-gray-400 text-[10px] text-center">{{ statLabel(stat.label) }}</p>
                <p v-if="stat.hint" class="text-gray-500 text-[9px] text-center leading-tight">{{ stat.hint }}</p>
            </Card>
        </div>
    </Card>
</template>

<script setup>
import Card from '../ui/Card.vue';
import StreakFlame from '../streak/StreakFlame.vue';
import { streakTier } from '../../data/learning/streak.js';
import { t as tr } from '../../i18n/index.js';

const STREAK_LABELS = ['Dia(s) de racha'];
const isStreak = (label) => STREAK_LABELS.includes(label);

// Las etiquetas llegan en español (también sirven de clave para colores y emojis); se traducen al mostrarlas
const STAT_KEYS = { 'Palabras aprendidas': 'palabras', 'Lecciones completadas': 'completadas', 'Lecciones perfectas': 'perfectas', 'Días estudiados': 'dias', 'Dia(s) de racha': 'racha', 'Mejor racha': 'mejor' }; // i18n-ok
const statLabel = (label) => (STAT_KEYS[label] ? tr('stats.' + STAT_KEYS[label]) : label);

defineProps({
    stats: {
        type: Array,
        required: true
    }
});

const getStatValue = (value) => {
    if (Array.isArray(value)) {
        return value[0]; // Toma el primer elemento del array
    }
    return value; // Si ya es un valor simple, lo devuelve tal cual
};

const getStatColor = (label) => {
    const colorMap = {
        'Lecciones perfectas': 'text-cempasuchil',
        'Días estudiados': 'text-orange-400', // i18n-ok
    };
    return colorMap[label] || 'text-white';
};

const getNumberColor = (label, value) => {
    // El número de la racha toma el color de su fuego
    if (isStreak(label)) return streakTier(Number(value) || 0).text;
    const numericValue = Number(value); // Asegura que sea número
    const streakLabels = ['Lecciones perfectas', 'Días estudiados', 'Dia(s) de racha', 'Mejor racha']; // i18n-ok

    if (!streakLabels.includes(label)) {
        return getStatColor(label);
    }

    if (numericValue === 1) {
        return 'text-white';
    } else if (numericValue === 2) {
        return getStatColor(label);
    } else if (numericValue >= 3) {
        return getStatColor(label);
    }

    return 'text-white';
};

const showStreakEmoji = (label, value) => {
    const numericValue = Number(value);
    const streakLabels = ['Lecciones perfectas', 'Días estudiados', 'Dia(s) de racha', 'Mejor racha']; // i18n-ok
    return streakLabels.includes(label) && numericValue >= 3;
};

const getStreakEmoji = (label, value) => {
    if (!showStreakEmoji(label, value)) return '';

    const emojis = {
        'Lecciones perfectas': '🏆',
        'Días estudiados': '📅', // i18n-ok
    };

    return emojis[label] || '🔥';
};
</script>