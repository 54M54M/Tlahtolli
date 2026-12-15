<template>
    <!-- keepGoing (src/data/learning/keepGoing.js): vista completa, no modal. Ánimo con 2 errores seguidos y
         ronda de corrección con 3 o más (antes de cada fallado sale «Un consejo», TipStep). -->
    <transition name="kg-fade">
        <section v-if="mode" class="fixed inset-0 z-[60] bg-surface-0 text-white flex flex-col" role="dialog" aria-modal="true"
            aria-labelledby="kg-title">
            <div class="flex-1 flex flex-col items-center justify-center text-center px-6 max-w-lg mx-auto w-full">
                <div class="relative mb-6">
                    <span class="absolute inset-4 rounded-full blur-2xl" :class="mode === 'correct' ? 'bg-azul-maya/25' : 'bg-turquesa/25'"></span>
                    <img :src="img" :alt="$t('KeepGoing.toch')" class="relative h-48 md:h-56 object-contain" />
                </div>
                <h2 id="kg-title" class="text-2xl md:text-3xl font-extrabold font-display mb-3"
                    :class="mode === 'correct' ? 'text-azul-maya' : 'text-turquesa'">{{ title }}</h2>
                <p class="text-gray-300 text-base md:text-lg mb-6">{{ message }}</p>
                <p v-if="mode === 'correct'" class="inline-flex items-center gap-1.5 text-sm font-semibold px-3 py-1.5 rounded-full bg-cempasuchil/15 text-cempasuchil">
                    <BoltIcon :size="16" />{{ $t('KeepGoing.estaRondaNoGastaEnergia') }}
                </p>
            </div>
            <div class="p-5 max-w-lg mx-auto w-full md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0 md:border-t md:border-gray-700">
                <div class="w-full flex flex-col gap-3 md:flex-row md:max-w-2xl md:mx-auto md:p-[4px]">
                    <button type="button" data-tl-sound="tap" @click="$emit('continue')"
                        class="w-full bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-4 md:py-3 px-6 rounded-lg uppercase">
                        {{ mode === 'correct' ? $t('KeepGoing.corregir') : $t('KeepGoing.seguir') }}
                    </button>
                </div>
            </div>
        </section>
    </transition>
</template>

<script setup>
import { computed, ref, watch } from 'vue'
import BoltIcon from '../tianquiz/BoltIcon.vue'
import { cheerMessage } from '../../data/learning/keepGoing.js'
import { tochRandom } from '../../data/app/toch.js'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({
    /** 'cheer' · 'correct' · null (oculto) */
    mode: { type: String, default: null },
})
defineEmits(['continue'])

const img = ref(tochRandom())
const cheer = ref(cheerMessage())
watch(() => props.mode, (m) => {
    if (!m) return
    img.value = tochRandom()
    cheer.value = cheerMessage()
})

const title = computed(() => props.mode === 'correct' ? tr('js.KeepGoing.hagamosUnaPausaParaCorregir') : tr('js.KeepGoing.tuPuedes'))
const message = computed(() => props.mode === 'correct'
    ? tr('js.KeepGoing.repasemosAhoraLoQueSe')
    : cheer.value)
</script>

<style scoped>
.kg-fade-enter-active, .kg-fade-leave-active { transition: opacity .2s ease; }
.kg-fade-enter-from, .kg-fade-leave-to { opacity: 0; }
</style>
