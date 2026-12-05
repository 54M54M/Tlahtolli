<template>
    <!-- Confirmación con el diseño de la app (en lugar de window.confirm) -->
    <Teleport to="body">
        <div v-if="open" class="fixed inset-0 z-[120] flex items-end md:items-center justify-center bg-black/60 md:p-4"
            role="alertdialog" aria-modal="true" :aria-labelledby="`${uid}-t`" :aria-describedby="message ? `${uid}-m` : undefined"
            @click.self="$emit('cancel')" @keydown.esc="$emit('cancel')">
            <div class="w-full md:max-w-sm bg-gray-800 border-t md:border border-gray-700 md:rounded-2xl p-5 text-center">
                <slot name="icon" />
                <h3 :id="`${uid}-t`" class="text-lg font-bold">{{ title }}</h3>
                <p v-if="message" :id="`${uid}-m`" class="text-sm text-gray-400 mt-1">{{ message }}</p>
                <div class="grid grid-cols-2 gap-3 mt-5">
                    <button ref="cancelBtn" type="button" class="py-3 rounded-lg bg-gray-700 hover:bg-gray-600 font-semibold"
                        @click="$emit('cancel')">{{ cancelText }}</button>
                    <button type="button" class="py-3 rounded-lg font-semibold text-white"
                        :class="danger ? 'bg-error-deep hover:bg-error-deep/90' : 'bg-turquesa-deep hover:bg-turquesa-deeper'"
                        @click="$emit('confirm')">{{ confirmText }}</button>
                </div>
            </div>
        </div>
    </Teleport>
</template>

<script setup>
import { nextTick, ref, watch } from 'vue'

const props = defineProps({
    open: { type: Boolean, default: false },
    title: { type: String, required: true },
    message: { type: String, default: '' },
    confirmText: { type: String, default: 'Aceptar' },
    cancelText: { type: String, default: 'Cancelar' },
    danger: { type: Boolean, default: false },
})
defineEmits(['confirm', 'cancel'])

const uid = `cd-${Math.random().toString(36).slice(2, 8)}`
const cancelBtn = ref(null)
// El foco va a «Cancelar» para que Enter no confirme por accidente
watch(() => props.open, async (v) => { if (v) { await nextTick(); cancelBtn.value?.focus() } })
</script>
