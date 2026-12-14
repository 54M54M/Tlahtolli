<template>
    <!-- «No puedo escribir ahora»: doble confirmación antes de saltar los ejercicios de escribir (src/data/learning/typingPause.js).
         Antes se saltaba de inmediato y la lección brincaba al siguiente ejercicio sin avisar. -->
    <Teleport to="body">
        <Transition name="tl-sheet">
            <div v-if="show" class="fixed inset-0 z-[60] bg-black/60 flex items-end md:items-center justify-center" @click.self="$emit('undo')">
                <div class="bg-surface-1 text-white w-full md:max-w-md rounded-t-2xl md:rounded-2xl p-5 pb-[max(1.25rem,env(safe-area-inset-bottom))]"
                    role="alertdialog" aria-modal="true" aria-labelledby="tl-skip-title">
                    <div class="mx-auto mb-4 h-1.5 w-12 rounded-full bg-line md:hidden" aria-hidden="true"></div>
                    <h2 id="tl-skip-title" class="text-xl font-extrabold text-cempasuchil leading-snug">
                        {{ $t('SkipTypingSheet.titulo', [minutes]) }}
                    </h2>
                    <p class="mt-2 text-sm text-gray-300">{{ $t('SkipTypingSheet.detalle') }}</p>
                    <div class="mt-5 flex flex-col gap-3">
                        <button type="button" class="w-full py-3 rounded-xl border-2 border-cempasuchil text-cempasuchil font-extrabold uppercase tracking-wide bg-transparent hover:bg-cempasuchil/10"
                            @click="$emit('undo')">{{ $t('SkipTypingSheet.deshacer') }}</button>
                        <button type="button" class="w-full py-3 rounded-xl bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold uppercase tracking-wide"
                            @click="$emit('confirm')">{{ $t('SkipTypingSheet.continuar') }}</button>
                    </div>
                </div>
            </div>
        </Transition>
    </Teleport>
</template>

<script setup>
defineProps({
    show: { type: Boolean, default: false },
    minutes: { type: Number, default: 15 },
})
defineEmits(['undo', 'confirm'])
</script>

<style scoped>
.tl-sheet-enter-active, .tl-sheet-leave-active { transition: opacity .18s ease; }
.tl-sheet-enter-from, .tl-sheet-leave-to { opacity: 0; }
</style>
