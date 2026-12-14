<template>
    <!-- Logros desbloqueados: mismas tarjetas que «Mis logros» (fondo, relieve y tamaños), en filas compactas -->
    <div>
        <h3 class="font-bold mb-2 md:mb-3 flex items-center gap-2">
            <span>🎖️</span>
            {{ $t('AchievementsList.logrosDesbloqueados') }}
        </h3>
        <div v-if="loading" class="text-center py-6">
            <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-white mx-auto"></div>
        </div>

        <div v-else-if="achievements.length > 0" class="space-y-2 md:space-y-3">
            <div v-for="item in achievements" :key="getAch(item).id"
                class="tl-raise rounded-lg bg-gray-700/30 p-3 flex items-center gap-3">
                <div class="w-10 h-10 shrink-0 rounded-lg flex items-center justify-center text-xl"
                    :style="{ backgroundColor: getRarityColorSafe(item, 0.125), color: getRarityColorSafe(item) }">
                    {{ getAch(item).icon }}
                </div>
                <div class="flex-1 min-w-0">
                    <p class="text-sm font-semibold truncate">{{ getAch(item).title }}</p>
                    <p class="text-xs text-gray-400">{{ getAch(item).description }}</p>
                    <p class="text-[11px] mt-0.5">
                        <span class="text-green-400">{{ $t('AchievementsList.n0Xp', [getAch(item).xpReward]) }}</span>
                        <span v-if="getDate(item)" class="text-gray-500"> · {{ formatDate(getDate(item)) }}</span>
                    </p>
                </div>
                <span v-if="getAch(item).rarity && getAch(item).rarity !== 'common'"
                    class="shrink-0 px-2 py-0.5 rounded-full text-[10px] text-white"
                    :style="{ backgroundColor: getRarityColorSafe(item) }">
                    {{ getRarityText(getAch(item).rarity) }}
                </span>
            </div>
        </div>

        <div v-else class="text-center py-8 text-gray-500">
            <div class="text-4xl mb-2">🏆</div>
            <p class="text-sm">{{ $t('AchievementsList.noHasDesbloqueadoLogrosTodavia') }}</p>
            <p class="text-xs mt-1">{{ $t('AchievementsList.completaLeccionesParaDesbloquearLogros') }}</p>
        </div>
    </div>
</template>

<script setup>
import { rarityColor } from '../../utils/palette.js';
import { t as tr } from '../../i18n/index.js'
import { dateLocale } from '../../i18n/index.js'

const props = defineProps({
    achievements: {
        type: Array,
        required: true,
        default: () => []
    },
    // Si true, cada item tiene forma { achievement, earnedAt }
    nested: {
        type: Boolean,
        default: false
    },
    loading: {
        type: Boolean,
        default: false
    }
});

const getAch = (item) => props.nested ? item.achievement : item;
const getDate = (item) => props.nested ? item.earnedAt : item.date;

const getRarityColorSafe = (item, alpha = 1) => rarityColor(getAch(item)?.rarity, alpha);

const formatDate = (dateString) => {
    if (!dateString) return '';
    try {
        // Parsear como fecha local para evitar desfase por zona horaria UTC
        const [year, month, day] = String(dateString).split('-').map(Number);
        return new Date(year, month - 1, day).toLocaleDateString(dateLocale(), { day: 'numeric', month: 'short', year: 'numeric' });
    } catch { return ''; }
};

const getRarityText = (rarity) =>
    ({ common: tr('js.AchievementsList.comun'), rare: tr('js.AchievementsList.raro'), epic: tr('js.AchievementsList.epico'), legendary: tr('js.AchievementsList.legendario') }[rarity] || rarity);
</script>