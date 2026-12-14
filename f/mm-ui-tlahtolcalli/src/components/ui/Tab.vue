<template>
    <div class="flex w-full bg-gray-800 rounded p-1 gap-1">
        <button v-for="tab in tabs" :key="tab.value"
            class="tl-flat text-xs py-1.5 px-2 rounded transition-colors flex-1 text-center truncate min-w-0" :class="{
                'bg-gray-700 text-white': modelValue === tab.value,
                'text-gray-400 hover:text-gray-300': modelValue !== tab.value
            }" @click="$emit('update:modelValue', tab.value)">
            <span class="relative inline-block">
                {{ tab.label }}
                <!-- tab.dot: aviso (p. ej. solicitudes o seguidores nuevos en Amigos) -->
                <span v-if="tab.dot" class="absolute top-0 -right-2 w-2 h-2 rounded-full bg-error" aria-hidden="true"></span>
            </span>
            <span v-if="tab.dot" class="sr-only">{{ $t('Tab.novedades') }}</span>
        </button>
    </div>
</template>

<script setup>
defineProps({
    tabs: {
        type: Array,
        required: true,
        validator: (value) => {
            return value.every(tab => tab.value && tab.label)
        }
    },
    modelValue: {
        type: String,
        required: true
    }
})

defineEmits(['update:modelValue'])
</script>