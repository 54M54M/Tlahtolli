<template>
    <Card class="bg-gray-800 rounded-lg p-4">
        <h3 class="font-bold mb-3">Preferencias de aprendizaje</h3>
        <div class="space-y-4">

            <!-- Diseño de las opciones y fichas de los ejercicios (src/data/uiPrefs.js, se guarda en este dispositivo) -->
            <div class="flex items-center justify-between gap-4">
                <div class="min-w-0">
                    <label for="pref-duo" class="block cursor-pointer">Relieve</label>
                </div>
                <label class="relative inline-flex items-center cursor-pointer shrink-0">
                    <input id="pref-duo" type="checkbox" v-model="duoButtons" class="sr-only peer">
                    <div class="w-11 h-6 bg-gray-700 peer-focus-visible:ring-2 peer-focus-visible:ring-turquesa rounded-full peer
                    peer-checked:after:translate-x-full peer-checked:after:border-white
                    after:content-[''] after:absolute after:top-[2px] after:left-[2px]
                    after:bg-white after:border-gray-300 after:border after:rounded-full
                    after:h-5 after:w-5 after:transition-all peer-checked:bg-turquesa-deep">
                    </div>
                </label>
            </div>

            <!-- Vista previa del diseño elegido -->
            <div class="flex gap-2" aria-hidden="true">
                <span class="tl-choice px-3 py-2 text-sm">Opción</span>
                <span class="tl-choice is-selected px-3 py-2 text-sm">Elegida</span>
                <span class="tl-choice is-correct px-3 py-2 text-sm">Correcta</span>
            </div>

            <!-- Recordatorio diario (src/data/push.js): por dispositivo, solo si el servidor lo tiene configurado -->
            <div v-if="pushState !== 'hidden'" class="pt-4 border-t border-gray-700 space-y-3">
                <div class="flex items-center justify-between gap-4">
                    <div class="min-w-0">
                        <label for="pref-reminder" class="block cursor-pointer">Recordatorio diario</label>
                        <p class="text-xs text-gray-400">Un aviso al día si aún no has estudiado, en este dispositivo.</p>
                    </div>
                    <label class="relative inline-flex items-center cursor-pointer shrink-0">
                        <input id="pref-reminder" type="checkbox" class="sr-only peer"
                            :checked="reminder.on" :disabled="pushBusy || pushState !== 'ok'" @change="toggleReminder">
                        <div class="w-11 h-6 bg-gray-700 peer-focus-visible:ring-2 peer-focus-visible:ring-turquesa rounded-full peer
                        peer-disabled:opacity-50
                        peer-checked:after:translate-x-full peer-checked:after:border-white
                        after:content-[''] after:absolute after:top-[2px] after:left-[2px]
                        after:bg-white after:border-gray-300 after:border after:rounded-full
                        after:h-5 after:w-5 after:transition-all peer-checked:bg-turquesa-deep">
                        </div>
                    </label>
                </div>

                <div v-if="reminder.on" class="flex items-center justify-between gap-3">
                    <label for="pref-reminder-at" class="text-sm text-gray-300">Hora</label>
                    <div class="flex items-center gap-2">
                        <input id="pref-reminder-at" type="time" step="900" :value="reminder.at" :disabled="pushBusy"
                            class="bg-surface-0 border border-gray-600 rounded-lg px-3 py-1.5 text-white focus:outline-none focus:border-turquesa"
                            @change="changeTime($event.target.value)">
                        <button type="button" :disabled="pushBusy"
                            class="text-sm px-3 py-1.5 rounded-lg border border-gray-600 hover:border-turquesa disabled:opacity-50"
                            @click="testReminder">Probar</button>
                    </div>
                </div>

                <p v-if="pushState === 'ios-install'" class="text-xs text-gray-400">
                    En iPhone o iPad, primero instala la app: Compartir → «Agregar a inicio», y ábrela desde ahí.
                </p>
                <p v-else-if="pushState === 'denied'" class="text-xs text-gray-400">
                    Las notificaciones están bloqueadas para Tlahtolcalli. Actívalas en los ajustes del navegador o del teléfono.
                </p>
                <p v-else-if="pushState === 'unsupported'" class="text-xs text-gray-400">
                    Este navegador no permite recordatorios.
                </p>
                <p v-if="pushMsg" class="text-xs" :class="pushErr ? 'text-red-400' : 'text-turquesa'" role="status">{{ pushMsg }}</p>
            </div>

            <!-- <div class="flex items-center justify-between">
                <div class="flex items-center gap-2">
                    <span>🔊</span>
                    <label>Efectos de sonido</label>
                </div>
                <label class="relative inline-flex items-center cursor-pointer">
                    <input type="checkbox" :checked="soundEffects"
                        @change="$emit('update:soundEffects', $event.target.checked)" class="sr-only peer">
                    <div class="w-11 h-6 bg-gray-700 peer-focus:outline-none rounded-full peer 
                    peer-checked:after:translate-x-full peer-checked:after:border-white 
                    after:content-[''] after:absolute after:top-[2px] after:left-[2px] 
                    after:bg-white after:border-gray-300 after:border after:rounded-full 
                    after:h-5 after:w-5 after:transition-all peer-checked:bg-green-500">
                    </div>
                </label>
            </div>

            <div class="flex items-center justify-between">
                <div class="flex items-center gap-2">
                    <span>🗣️</span>
                    <label>Pronunciación automática</label>
                </div>
                <label class="relative inline-flex items-center cursor-pointer">
                    <input type="checkbox" :checked="autoPronunciation"
                        @change="$emit('update:autoPronunciation', $event.target.checked)" class="sr-only peer">
                    <div class="w-11 h-6 bg-gray-700 peer-focus:outline-none rounded-full peer 
                    peer-checked:after:translate-x-full peer-checked:after:border-white 
                    after:content-[''] after:absolute after:top-[2px] after:left-[2px] 
                    after:bg-white after:border-gray-300 after:border after:rounded-full 
                    after:h-5 after:w-5 after:transition-all peer-checked:bg-green-500">
                    </div>
                </label>
            </div>

            <div class="flex items-center justify-between">
                <div class="flex items-center gap-2">
                    <span>🌙</span>
                    <label>Modo oscuro</label>
                </div>
                <label class="relative inline-flex items-center cursor-pointer">
                    <input type="checkbox" :checked="darkMode" @change="$emit('update:darkMode', $event.target.checked)"
                        class="sr-only peer">
                    <div class="w-11 h-6 bg-gray-700 peer-focus:outline-none rounded-full peer 
                    peer-checked:after:translate-x-full peer-checked:after:border-white 
                    after:content-[''] after:absolute after:top-[2px] after:left-[2px] 
                    after:bg-white after:border-gray-300 after:border after:rounded-full 
                    after:h-5 after:w-5 after:transition-all peer-checked:bg-green-500">
                    </div>
                </label>
            </div> -->

        </div>
    </Card>
</template>

<script setup>
import { onMounted, ref } from 'vue';
import Card from './Card.vue';
import { duoButtons } from '../data/uiPrefs.js';
import { reminder, support, serverEnabled, enable, disable, sendTest } from '../data/push.js';

// 'hidden' (el servidor no tiene recordatorios) | 'ok' | 'ios-install' | 'denied' | 'unsupported'
const pushState = ref('hidden');
const pushBusy = ref(false);
const pushMsg = ref('');
const pushErr = ref(false);

onMounted(async () => {
    if (!(await serverEnabled())) return;
    pushState.value = support();
});

async function busy(fn, ok) {
    pushBusy.value = true;
    pushMsg.value = '';
    try {
        await fn();
        pushErr.value = false;
        pushMsg.value = ok || '';
    } catch (e) {
        pushErr.value = true;
        pushMsg.value = e?.message || 'No se pudo guardar. Intenta de nuevo.';
        pushState.value = support();
    } finally {
        pushBusy.value = false;
    }
}

const toggleReminder = (e) => {
    const on = e.target.checked;
    e.target.checked = reminder.value.on;   // se marca cuando el servidor confirma
    return on
        ? busy(() => enable(), `Listo: te avisamos a las ${reminder.value.at} si no has estudiado.`)
        : busy(() => disable(), 'Recordatorio desactivado en este dispositivo.');
};

const changeTime = (at) => {
    if (!/^\d{2}:\d{2}$/.test(at)) return;
    busy(() => enable(at), `Hora guardada: ${at}.`);
};

const testReminder = () => busy(() => sendTest(), 'Enviado. Si no lo ves, revisa que las notificaciones estén permitidas.');

defineProps({
    preferredDialect: {
        type: String,
        default: 'all'
    },
    soundEffects: {
        type: Boolean,
        default: true
    },
    autoPronunciation: {
        type: Boolean,
        default: true
    },
    darkMode: {
        type: Boolean,
        default: true
    }
});

defineEmits([
    'update:preferredDialect',
    'update:soundEffects',
    'update:autoPronunciation',
    'update:darkMode'
]);
</script>