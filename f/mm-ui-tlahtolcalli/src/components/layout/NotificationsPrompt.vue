<template>
    <!-- Invitación al recordatorio diario: una vez por cuenta y dispositivo, después de la bienvenida y antes
         del aviso de verificar correo (VerifyEmailModal espera a que esto se decida). Se cambia luego en
         Perfil → Ajustes → Notificaciones. -->
    <Teleport to="body">
        <transition name="np">
            <div v-if="pushPrompt.open" class="fixed inset-0 z-[110] flex items-end md:items-center justify-center bg-black/50 md:bg-black/70 md:p-4"
                role="dialog" aria-modal="true" aria-labelledby="np-title" @keydown.esc="close" tabindex="-1" ref="root">
                <div class="np-panel w-full bg-gray-800 border-t border-gray-700 p-4 pb-6
                            md:max-w-md md:rounded-2xl md:border md:p-8 md:shadow-2xl">
                    <div class="max-w-2xl mx-auto">
                        <div class="flex justify-center mb-4">
                            <div class="w-16 h-16 rounded-full flex items-center justify-center border-2 border-turquesa bg-turquesa/10">
                                <svg class="w-8 h-8 text-turquesa np-bell" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                                    stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9" />
                                    <path d="M13.7 21a2 2 0 0 1-3.4 0" />
                                </svg>
                            </div>
                        </div>

                        <h3 id="np-title" class="text-lg md:text-2xl font-semibold text-center mb-2">{{ $t('NotificationsPrompt.teRecordamosEstudiar') }}</h3>
                        <p class="text-gray-300 text-center mb-4">
                            {{ $t('NotificationsPrompt.teAvisamosHasta3Veces') }}
                        </p>

                        <p v-if="msg" class="mb-4 text-sm text-center" :class="ok ? 'text-turquesa' : 'text-error'" role="status">{{ msg }}</p>

                        <div class="grid gap-3">
                            <template v-if="!ok">
                                <button @click="activate" :disabled="busy"
                                    class="bg-turquesa-deep hover:bg-turquesa-deeper disabled:opacity-60 text-white py-4 md:py-3 px-3 rounded-lg font-semibold transition-colors">
                                    {{ busy ? $t('NotificationsPrompt.activando') : $t('NotificationsPrompt.activarRecordatorio') }}
                                </button>
                                <button @click="close" :disabled="busy"
                                    class="bg-gray-700 hover:bg-gray-600 text-white py-4 md:py-3 px-4 rounded-lg font-semibold transition-colors">
                                    {{ $t('NotificationsPrompt.ahoraNo') }}
                                </button>
                            </template>
                            <template v-else>
                                <button @click="test" :disabled="busy"
                                    class="border border-turquesa-deep hover:border-turquesa text-turquesa py-4 md:py-3 px-3 rounded-lg font-semibold transition-colors">
                                    {{ $t('NotificationsPrompt.probarAviso') }}
                                </button>
                                <button @click="close"
                                    class="bg-turquesa-deep hover:bg-turquesa-deeper text-white py-4 md:py-3 px-3 rounded-lg font-semibold transition-colors">
                                    {{ $t('NotificationsPrompt.listo') }}
                                </button>
                            </template>
                        </div>
                        <p class="mt-3 text-xs text-gray-400 text-center">
                            {{ $t('NotificationsPrompt.puedesCambiarloCuandoQuierasEn') }}
                        </p>
                    </div>
                </div>
            </div>
        </transition>
    </Teleport>
</template>

<script setup>
import { nextTick, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useAuthStore } from '../../stores/auth.js'
import { isWelcomePending } from '../../data/learning/welcome.js'
import { pushPrompt, wasPrompted, markPrompted, support, serverEnabled, reminder, enable, sendTest } from '../../data/account/push.js'
import { t as tr } from '../../i18n/index.js'

// Mismas pantallas donde no sale el aviso de correo: no interrumpir lecciones ni la bienvenida
const HIDDEN_ON = ['LanguageSelection', 'Bienvenida', 'Leccion', 'NivelRapido', 'EditarPerfil', 'VerificarCorreo', 'Preferencias']

const auth = useAuthStore()
const route = useRoute()
const root = ref(null)
const busy = ref(false)
const msg = ref('')
const ok = ref(false)
let checking = false

const decide = (open) => { pushPrompt.value = { decided: true, open } }

// Se decide cuando ya hay usuario e idioma y no estamos en una lección/bienvenida
watch(() => [auth.user?.id, auth.isLanguageReady, route.name], async ([id, ready, name]) => {
    if (pushPrompt.value.decided || checking) return
    if (!id || !ready || HIDDEN_ON.includes(name) || isWelcomePending()) return   // aún no; el aviso de correo espera
    checking = true
    try {
        const ask = !wasPrompted(id) && !reminder.value.on && support() === 'ok'
            && Notification.permission === 'default' && await serverEnabled()
        // Pudo cambiar de pantalla mientras se consultaba el servidor
        decide(ask && !HIDDEN_ON.includes(route.name))
        if (ask) markPrompted(id)
    } catch {
        decide(false)
    } finally {
        checking = false
    }
}, { immediate: true })

// Otra cuenta en el mismo dispositivo: se vuelve a decidir
watch(() => auth.user?.id, (id, prev) => {
    if (prev && id !== prev) pushPrompt.value = { decided: false, open: false }
})

watch(() => pushPrompt.value.open, async (v) => {
    document.body.style.overflow = v ? 'hidden' : ''
    if (v) { await nextTick(); root.value?.focus() }
})

async function run(fn, okText) {
    busy.value = true
    msg.value = ''
    try {
        await fn()
        ok.value = true
        msg.value = okText
    } catch (e) {
        msg.value = e?.message || tr('js.NotificationsPrompt.noSePudoActivarIntenta')
    } finally {
        busy.value = false
    }
}

const activate = () => run(() => enable(), tr('js.NotificationsPrompt.listoSiUnDiaNo'))
const test = async () => {
    await run(() => sendTest(), tr('js.NotificationsPrompt.enviadoDebeLlegarteEnUnos'))
}

function close() {
    pushPrompt.value = { decided: true, open: false }
}
</script>

<style scoped>
.np-enter-active, .np-leave-active { transition: opacity .25s ease; }
.np-enter-active .np-panel, .np-leave-active .np-panel { transition: transform .25s ease; }
.np-enter-from, .np-leave-to { opacity: 0; }
.np-enter-from .np-panel, .np-leave-to .np-panel { transform: translateY(100%); }
@media (min-width: 768px) {
    .np-enter-from .np-panel, .np-leave-to .np-panel { transform: scale(.95); }
}
.np-bell { transform-origin: 50% 10%; animation: ring 1.6s ease-in-out 0.4s 2; }
@keyframes ring {
    0%, 100% { transform: rotate(0); }
    15% { transform: rotate(14deg); }
    30% { transform: rotate(-12deg); }
    45% { transform: rotate(8deg); }
    60% { transform: rotate(-5deg); }
}
@media (prefers-reduced-motion: reduce) {
    .np-bell { animation: none; }
}
</style>
