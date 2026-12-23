<template>
    <!-- Celular: pegado abajo (como las demás hojas); escritorio: al centro -->
    <div v-if="show" class="fixed inset-0 flex items-end md:items-center justify-center bg-black bg-opacity-50 z-50 md:p-4">
        <div class="bg-gray-800 border-t md:border border-gray-700 rounded-t-2xl md:rounded-lg md:max-w-md w-full p-6 pb-[max(1.5rem,env(safe-area-inset-bottom))]">
            <img :src="tochTriste" alt="" class="mx-auto w-24 md:w-28 mb-4 select-none" draggable="false">
            <div class="mb-4 text-center">
                <h3 class="text-2xl font-semibold text-yellow-400">{{ title || $t('ExitConfirmModal.salirDeLaLeccion') }}</h3>
            </div>
            <p class="text-gray-300 mb-6 text-center">{{ message || $t('ExitConfirmModal.siSalesAhoraPerderasEl') }}</p>
            <div class="flex flex-col space-y-3">  <!-- botones apilados también en escritorio (igual que en el celular) -->
                <button @click="handleClose"
                    class="w-full bg-turquesa-deep hover:bg-turquesa-deeper text-white py-2 px-4 rounded-lg transition-colors">
                    {{ stayLabel || $t('ExitConfirmModal.continuarLeccion') }}
                </button>
                <button @click="handleConfirm"
                    class="w-full bg-gray-700 hover:bg-gray-600 text-white py-2 px-4 rounded-lg transition-colors">
                    {{ $t('ExitConfirmModal.salir') }}
                </button>
            </div>
        </div>
    </div>
</template>

<script>
import { toch, TOCH_TRISTE } from '../../data/app/toch.js'

export default {
    name: 'ExitConfirmModal',
    data() {
        return { tochTriste: toch(TOCH_TRISTE) }
    },
    props: {
        show: {
            type: Boolean,
            default: false
        },
        // Textos para repasos y memorama (mismo diseño que al salir de una lección); vacíos = los de la lección
        title: { type: String, default: '' },
        message: { type: String, default: '' },
        stayLabel: { type: String, default: '' }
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