<template>
    <div class="bg-surface-0">
        <Header variant="simple" :title="$t('StatsView.estadisticas')" class="md:hidden pt-6 md:pt-5" />
        <!-- ProgressAside adaptado para móvil -->
        <ProgressAside :class="statsClasses" />

        <!-- easter egg -->
        <div v-if="screenWidth >= 768" class="text-4xl pt-40 italic text-center py-2">
            <h1>
                {{ $t('StatsView.comoLlegasteAqui') }} <br>
                {{ $t('StatsView.queHacesEnEstaSeccion') }}
            </h1>
        </div>

    </div>
</template>

<script>
import ProgressAside from '../../components/progress/ProgressAside.vue'
import Header from '../../components/layout/vHeader.vue';
import { ref, onMounted, onUnmounted, computed } from 'vue'

export default {
    name: 'StatsView',
    components: {
        ProgressAside,
        Header
    },
    setup() {
        const screenWidth = ref(0)
        const screenHeight = ref(0)

        // Computed para las clases del ProgressAside
        const statsClasses = computed(() => {
            // Móvil: 16 px entre el título y la primera tarjeta, igual que el margen lateral
            if (screenWidth.value >= 768) {
                return 'pt-4 pb-20 max-w-lg mx-auto'
            } else {
                return 'pt-[2px] pb-20 w-full'
            }
        })

        // Función para actualizar dimensiones
        const updateDimensions = () => {
            screenWidth.value = window.innerWidth
            screenHeight.value = window.innerHeight
        }

        onMounted(() => {
            updateDimensions()
            window.addEventListener('resize', updateDimensions)
        })

        onUnmounted(() => {
            window.removeEventListener('resize', updateDimensions)
        })

        return {
            screenWidth,
            screenHeight,
            statsClasses
        }
    }
}
</script>