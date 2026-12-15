<template>
    <!-- Portada de una práctica (memorama, repaso de errores): título, Empezar y la lista de palabras que entran. -->
    <div class="bg-surface-0 text-white">
        <Header variant="simple" title="" show-back history-back :back-route="backRoute" class="pt-6 md:pt-5" />

        <main class="pt-2 md:pt-8 pb-24 md:pb-8 w-full md:max-w-xl mx-auto">
            <div class="flex items-center gap-4 px-1">
                <h1 class="flex-1 text-2xl font-bold leading-tight">{{ title }}</h1>
                <div class="w-16 h-16 shrink-0 rounded-2xl flex items-center justify-center" :class="boxClass" aria-hidden="true">
                    <slot name="icon" />
                </div>
            </div>

            <button type="button" data-tl-sound="tap" @click="$emit('start')"
                class="mt-5 bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg w-full uppercase">
                {{ $t('PracticeIntro.empezar') }}
            </button>

            <h2 class="mt-8 mb-3 px-1 text-lg font-bold">{{ countLabel }}</h2>
            <ul class="bg-gray-800 rounded-lg divide-y divide-gray-700" translate="no">
                <li v-for="w in words" :key="w.word" class="px-4 py-3">
                    <p class="font-semibold">{{ w.word }}</p>
                    <p class="text-sm text-gray-400">{{ w.translation }}</p>
                </li>
            </ul>
        </main>
    </div>
</template>

<script setup>
import Header from '../layout/vHeader.vue'

defineProps({
    title: { type: String, required: true },
    countLabel: { type: String, required: true },
    /** [{ word, translation }] */
    words: { type: Array, default: () => [] },
    boxClass: { type: String, default: 'bg-turquesa/15 text-turquesa' },
    backRoute: { type: String, default: '/app/practica' },
})
defineEmits(['start'])
</script>
