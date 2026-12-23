<template>
    <!-- Mismo diseño que ExitConfirmModal: celular pegado abajo; escritorio al centro -->
    <div v-if="show" class="fixed inset-0 flex items-end md:items-center justify-center bg-black bg-opacity-50 z-50 md:p-4">
        <div class="bg-gray-800 border-t md:border border-gray-700 rounded-t-2xl md:rounded-lg md:max-w-md w-full p-6 pb-[max(1.5rem,env(safe-area-inset-bottom))]">
            <h3 class="text-2xl font-semibold text-yellow-400 text-center mb-4">{{ title }}</h3>
            <p class="text-gray-300 mb-6 text-center">{{ message }}</p>
            <div class="flex flex-col space-y-3">
                <button @click="handleClose"
                    class="w-full bg-turquesa-deep hover:bg-turquesa-deeper text-white py-2 px-4 rounded-lg transition-colors">
                    {{ closeButtonText }}
                </button>
                <button @click="handleConfirm"
                    class="w-full bg-gray-700 hover:bg-gray-600 text-white py-2 px-4 rounded-lg transition-colors">
                    {{ confirmButtonText }}
                </button>
            </div>
        </div>
    </div>
</template>

<script>
import { t as tr } from '../../i18n/index.js'
export default {
    name: 'WarningModal',
    props: {
        show: {
            type: Boolean,
            default: false
        },
        title: {
            type: String,
            default: tr('js.WarningModal.esperaNoTeVayas')
        },
        message: {
            type: String,
            default: tr('js.WarningModal.perderasTuProgresoSiTe')
        },
        closeButtonText: {
            type: String,
            default: 'Seguir aprendiendo'
        },
        confirmButtonText: {
            type: String,
            default: tr('js.WarningModal.terminarSesion')
        }
    },
    methods: {
        handleClose() {
            this.$emit('close');
        },
        handleConfirm() {
            this.$emit('confirm');
        }
    }
};
</script>