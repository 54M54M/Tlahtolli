<template>
    <Card class="bg-gray-800 rounded-lg p-4">
        <h3 class="font-bold mb-3">Preferencias de aprendizaje</h3>
        <div class="space-y-4">

            <!-- Diseño de las opciones y fichas de los ejercicios (src/data/account/uiPrefs.js, se guarda en este dispositivo) -->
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

            <!-- Sonidos y vibración (src/data/app/feedback.js, se guardan en este dispositivo) -->
            <div class="pt-4 border-t border-gray-700 space-y-4">
                <div class="flex items-center justify-between gap-4">
                    <div class="min-w-0">
                        <label for="pref-sound" class="block cursor-pointer">Sonidos</label>
                        <p class="text-xs text-gray-400">Al acertar, al fallar y al tocar una opción.</p>
                    </div>
                <label class="relative inline-flex items-center cursor-pointer shrink-0">
                    <input id="pref-sound" type="checkbox" v-model="soundOn" class="sr-only peer">
                    <div class="w-11 h-6 bg-gray-700 peer-focus-visible:ring-2 peer-focus-visible:ring-turquesa rounded-full peer
                    peer-checked:after:translate-x-full peer-checked:after:border-white
                    after:content-[''] after:absolute after:top-[2px] after:left-[2px]
                    after:bg-white after:border-gray-300 after:border after:rounded-full
                    after:h-5 after:w-5 after:transition-all peer-checked:bg-turquesa-deep">
                    </div>
                </label>
                </div>
                <div v-if="canVibrate" class="flex items-center justify-between gap-4">
                    <div class="min-w-0">
                        <label for="pref-vibration" class="block cursor-pointer">Vibración</label>
                        <p class="text-xs text-gray-400">Una vibración corta con cada respuesta.</p>
                    </div>
                <label class="relative inline-flex items-center cursor-pointer shrink-0">
                    <input id="pref-vibration" type="checkbox" v-model="vibrationOn" class="sr-only peer">
                    <div class="w-11 h-6 bg-gray-700 peer-focus-visible:ring-2 peer-focus-visible:ring-turquesa rounded-full peer
                    peer-checked:after:translate-x-full peer-checked:after:border-white
                    after:content-[''] after:absolute after:top-[2px] after:left-[2px]
                    after:bg-white after:border-gray-300 after:border after:rounded-full
                    after:h-5 after:w-5 after:transition-all peer-checked:bg-turquesa-deep">
                    </div>
                </label>
                </div>
            </div>

            <!-- Privacidad: perfil público (cualquiera con sesión lo ve y lo sigue) o privado (seguir pide permiso) -->
            <div v-if="profilePublic !== null" class="pt-4 border-t border-gray-700 space-y-2">
                <div class="flex items-center justify-between gap-4">
                    <div class="min-w-0">
                        <label for="pref-public" class="block cursor-pointer">Perfil público</label>
                        <p class="text-xs text-gray-400">
                            {{ profilePublic
                                ? 'Cualquier persona con cuenta puede ver tu progreso y seguirte.'
                                : 'Solo tus seguidores aprobados ven tu progreso; quien quiera seguirte te envía una solicitud.' }}
                        </p>
                    </div>
                    <label class="relative inline-flex items-center cursor-pointer shrink-0">
                        <input id="pref-public" type="checkbox" class="sr-only peer" :checked="profilePublic" :disabled="publicBusy"
                            @change="togglePublic">
                        <div class="w-11 h-6 bg-gray-700 peer-focus-visible:ring-2 peer-focus-visible:ring-turquesa rounded-full peer
                        peer-disabled:opacity-50
                        peer-checked:after:translate-x-full peer-checked:after:border-white
                        after:content-[''] after:absolute after:top-[2px] after:left-[2px]
                        after:bg-white after:border-gray-300 after:border after:rounded-full
                        after:h-5 after:w-5 after:transition-all peer-checked:bg-turquesa-deep">
                        </div>
                    </label>
                </div>
                <p v-if="publicMsg" class="text-xs text-turquesa" role="status">{{ publicMsg }}</p>

                <!-- Usuarios bloqueados: no ven tu perfil ni te siguen, y no aparecen en tus listas -->
                <details v-if="blocked.length" class="pt-2">
                    <summary class="cursor-pointer text-sm text-gray-300">Usuarios bloqueados ({{ blocked.length }})</summary>
                    <ul class="mt-2 divide-y divide-gray-700">
                        <li v-for="b in blocked" :key="b.username" class="flex items-center justify-between gap-3 py-2">
                            <span class="text-sm truncate">@{{ b.username }}</span>
                            <button type="button" :disabled="unblocking === b.username"
                                class="text-xs px-3 py-1.5 rounded-lg bg-gray-700 hover:bg-gray-600 font-semibold disabled:opacity-50"
                                @click="unblock(b.username)">Desbloquear</button>
                        </li>
                    </ul>
                </details>
            </div>

            <!-- Recordatorio diario (src/data/account/push.js): de la cuenta (todos los idiomas), se activa por dispositivo;
                 solo si el servidor lo tiene configurado -->
            <div v-if="pushState !== 'hidden'" class="pt-4 border-t border-gray-700 space-y-3">
                <div class="flex items-center justify-between gap-4">
                    <div class="min-w-0">
                        <label for="pref-reminder" class="block cursor-pointer">Recordatorio diario</label>
                        <p class="text-xs text-gray-400">Hasta 3 avisos al día (9 a. m., 3 p. m. y 8 p. m.) mientras ese día no estudies en ningún idioma. Nunca de noche.</p>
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

                <div v-if="reminder.on" class="flex justify-end">
                    <button type="button" :disabled="pushBusy"
                        class="text-sm px-3 py-1.5 rounded-lg border border-gray-600 hover:border-turquesa disabled:opacity-50"
                        @click="testReminder">Probar aviso</button>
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
                <p v-if="pushErr && pushDetail" class="text-[11px] text-gray-500 font-mono break-words">Detalle: {{ pushDetail }}</p>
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
import { onMounted, ref, watch } from 'vue';
import Card from '../ui/Card.vue';
import { duoButtons } from '../../data/account/uiPrefs.js';
import { soundOn, vibrationOn, canVibrate, feedback } from '../../data/app/feedback.js';

// Al encender sonido o vibración se escucha / se siente una muestra
watch([soundOn, vibrationOn], ([s, v], [ps, pv]) => { if ((s && !ps) || (v && !pv)) feedback('success'); });
import { profilesApi } from '../../api/apiClient.js';
import { reminder, support, serverEnabled, enable, disable, sendTest, syncReminder } from '../../data/account/push.js';

// 'hidden' (el servidor no tiene recordatorios) | 'ok' | 'ios-install' | 'denied' | 'unsupported'
const pushState = ref('hidden');
const pushBusy = ref(false);
const pushMsg = ref('');
const pushDetail = ref('');   // detalle técnico del navegador cuando falla la suscripción
const pushErr = ref(false);

// Perfil público/privado (GET /profiles/me); null mientras carga o sin conexión
const profilePublic = ref(null);
const publicBusy = ref(false);
const publicMsg = ref('');
const blocked = ref([]);
const unblocking = ref('');
onMounted(async () => {
    try { profilePublic.value = (await profilesApi.me())?.isPublic !== false; } catch { /* sin conexión */ }
    try { blocked.value = (await profilesApi.blocks()) || []; } catch { /* sin conexión */ }
});
async function unblock(username) {
    unblocking.value = username;
    try {
        await profilesApi.unblock(username);
        blocked.value = blocked.value.filter((b) => b.username !== username);
    } catch { } finally {
        unblocking.value = '';
    }
}
async function togglePublic(e) {
    const value = e.target.checked;
    e.target.checked = profilePublic.value;   // se marca cuando el servidor confirma
    publicBusy.value = true;
    publicMsg.value = '';
    try {
        const r = await profilesApi.setPublic(value);
        profilePublic.value = r?.profilePublic ?? value;
        publicMsg.value = profilePublic.value
            ? 'Tu perfil es público. Las solicitudes pendientes se aceptaron.'
            : 'Tu perfil es privado. Quien ya te sigue lo sigue viendo.';
    } catch { } finally {
        publicBusy.value = false;
    }
}

onMounted(async () => {
    if (!(await serverEnabled())) return;
    pushState.value = support();
    syncReminder();   // muestra el estado real de este dispositivo
});

async function busy(fn, ok) {
    pushBusy.value = true;
    pushMsg.value = '';
    pushDetail.value = '';
    try {
        await fn();
        pushErr.value = false;
        pushMsg.value = ok || '';
    } catch (e) {
        pushErr.value = true;
        pushMsg.value = e?.message || 'No se pudo guardar. Intenta de nuevo.';
        pushDetail.value = e?.detail || '';
        pushState.value = support();
    } finally {
        pushBusy.value = false;
    }
}

const toggleReminder = (e) => {
    const on = e.target.checked;
    e.target.checked = reminder.value.on;   // se marca cuando el servidor confirma
    return on
        ? busy(() => enable(), 'Listo: si un día no has estudiado, te mandamos un aviso.')
        : busy(() => disable(), 'Recordatorio desactivado en este dispositivo.');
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