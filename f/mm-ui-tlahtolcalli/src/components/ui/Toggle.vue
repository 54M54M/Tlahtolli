<template>
    <!-- Interruptor de la app (mismo diseño en Preferencias, Notificaciones y Privacidad) -->
    <div class="flex items-center justify-between gap-4">
        <div class="min-w-0">
            <label :for="id" class="block cursor-pointer">{{ label }}</label>
            <p v-if="hint" class="text-xs text-gray-400">{{ hint }}</p>
            <slot />
        </div>
        <label class="relative inline-flex items-center cursor-pointer shrink-0">
            <input :id="id" type="checkbox" class="sr-only peer" :checked="modelValue" :disabled="disabled"
                @change="onChange">
            <div class="w-11 h-6 bg-gray-700 peer-focus-visible:ring-2 peer-focus-visible:ring-turquesa rounded-full peer
            peer-disabled:opacity-50
            peer-checked:after:translate-x-full peer-checked:after:border-white
            after:content-[''] after:absolute after:top-[2px] after:left-[2px]
            after:bg-white after:border-gray-300 after:border after:rounded-full
            after:h-5 after:w-5 after:transition-all peer-checked:bg-turquesa-deep">
            </div>
        </label>
    </div>
</template>

<script setup>
// v-model para preferencias locales; con :confirm el valor no cambia solo: el padre lo cambia cuando el servidor responde
const props = defineProps({
    id: { type: String, required: true },
    label: { type: String, required: true },
    hint: { type: String, default: '' },
    modelValue: { type: Boolean, default: false },
    disabled: { type: Boolean, default: false },
    confirm: { type: Boolean, default: false },
})
const emit = defineEmits(['update:modelValue', 'change'])
function onChange(e) {
    const value = e.target.checked
    if (props.confirm) e.target.checked = props.modelValue
    emit('update:modelValue', value)
    emit('change', value)
}
</script>
