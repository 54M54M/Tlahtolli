<template>
    <!-- Hoja del botón «Más» de la barra (celular): Novedades, Tabla de la semana y Centro de práctica. Mismo diseño que LetterSheet,
         pegada arriba de la barra (bottom = alto de la barra) para que sus botones sigan a la vista. -->
    <Teleport to="body">
        <div v-if="show" class="fixed inset-x-0 top-0 z-[60] bg-black/60 flex items-end justify-center" :style="{ bottom: `${offset}px` }"
            @click.self="$emit('close')">
            <div class="bg-surface-1 text-white w-full rounded-t-2xl p-5"
                role="dialog" aria-modal="true" :aria-label="$t('MoreSheet.mas')">
                <div class="flex items-center justify-between mb-2">
                    <h3 class="text-lg font-semibold">{{ $t('MoreSheet.mas') }}</h3>
                    <button type="button" class="text-gray-400 hover:text-white text-xl leading-none px-1" :aria-label="$t('LetterSheet.cerrar')" @click="$emit('close')">✕</button>
                </div>
                <div class="space-y-1">
                    <button type="button" class="w-full flex items-center gap-3 p-3 rounded-lg hover:bg-gray-700 text-left" @click="go('/app/novedades')">
                        <span class="relative w-8 h-8 flex items-center justify-center">
                            <NoticeDot :show="dot" position="top-0.5 right-0.5" />
                            <NovedadesIcon />
                        </span>
                        <span class="flex-1 font-semibold">{{ $t('MobileNav.novedades') }}</span>
                        <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
                    </button>
                    <button type="button" class="w-full flex items-center gap-3 p-3 rounded-lg hover:bg-gray-700 text-left" @click="go('/app/tabla-semana')">
                        <span class="w-8 h-8 flex items-center justify-center"><Trophy class="w-5 h-5" /></span>
                        <span class="flex-1 font-semibold">{{ $t('MoreSheet.tablaDeLaSemana') }}</span>
                        <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
                    </button>
                    <button type="button" class="w-full flex items-center gap-3 p-3 rounded-lg hover:bg-gray-700 text-left" @click="go('/app/practica')">
                        <span class="w-8 h-8 flex items-center justify-center"><Shapes class="w-5 h-5" /></span>
                        <span class="flex-1 font-semibold">{{ $t('MoreSheet.centroDePractica') }}</span>
                        <span class="text-turquesa text-xl leading-none" aria-hidden="true">›</span>
                    </button>
                </div>
            </div>
        </div>
    </Teleport>
</template>

<script setup>
import { useRouter } from 'vue-router'
import { Shapes, Trophy } from 'lucide-vue-next'
import NoticeDot from '../social/NoticeDot.vue'
import NovedadesIcon from '../social/NovedadesIcon.vue'

defineProps({
    show: { type: Boolean, default: false },
    dot: { type: Boolean, default: false },
    /** Alto de la barra de navegación (px): la hoja queda justo encima */
    offset: { type: Number, default: 0 },
})
const emit = defineEmits(['close'])
const router = useRouter()

function go(path) {
    emit('close')
    router.push(path)
}
</script>
