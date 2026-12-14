<template>
    <div class="min-h-screen flex items-center justify-center px-4 py-8 bg-surface-0 text-white">
        <div class="w-full max-w-md bg-surface-6 rounded-xl p-6 md:p-8 shadow-lg space-y-5">
            <div class="text-center space-y-1">
                <p class="text-xs tracking-widest uppercase text-turquesa font-bold">{{ $t('ChooseUsernameView.tlahtolcalli') }}</p>
                <h1 class="text-2xl font-bold">{{ $t('ChooseUsernameView.bienvenido0', [firstName]) }}</h1>
                <p class="text-sm text-gray-400">{{ $t('ChooseUsernameView.esteSeraTuNombreDe') }}</p>
            </div>

            <div class="flex justify-center">
                <AvatarStage :name="username.trim() || current" :size="88" />
            </div>

            <div>
                <label class="block text-sm font-medium mb-1 text-gray-300">{{ $t('ChooseUsernameView.usuario') }}</label>
                <input v-model="username" @input="check" type="text" v-bind="USERNAME_INPUT" autocomplete="username"
                    class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors"
                    @keyup.enter="save" />
                <p v-if="state === 'checking'" class="mt-1 text-xs text-gray-400">{{ $t('ChooseUsernameView.revisando') }}</p>
                <p v-else-if="state === 'ok'" class="mt-1 text-xs text-turquesa">{{ $t('ChooseUsernameView.disponible') }}</p>
                <p v-else-if="state === 'bad'" class="mt-1 text-xs text-error">{{ reason }}</p>
                <p class="mt-1 text-xs text-gray-400">
                    {{ $t('ChooseUsernameView.de3A30Caracteres', [cooldown]) }}
                </p>
            </div>

            <div v-if="errorMsg" class="p-3 bg-error-soft/40 border border-error rounded-lg text-error text-sm">{{ errorMsg }}</div>

            <button @click="save" :disabled="saving || state === 'bad' || state === 'checking'"
                class="w-full bg-turquesa-deep hover:bg-turquesa-deeper disabled:opacity-50 text-white font-bold py-3 rounded-lg transition-colors">
                {{ saving ? $t('ChooseUsernameView.guardando') : changed ? $t('ChooseUsernameView.usarEsteUsuario') : $t('ChooseUsernameView.continuar') }}
            </button>

            <button @click="logout" class="w-full text-sm text-gray-400 hover:text-white">{{ $t('ChooseUsernameView.salir') }}</button>
        </div>
    </div>
</template>

<script setup>
import { ref, computed, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import { accountApi } from '../../api/apiClient'
import AvatarStage from '../../components/account/AvatarStage.vue'
import { noSpaces, USERNAME_INPUT } from '../../data/account/username.js'
import { t as tr } from '../../i18n/index.js'

const router = useRouter()
const authStore = useAuthStore()

const current = authStore.user?.username || ''
const username = ref(current)
watch(username, (v) => { const c = noSpaces(v); if (c !== v) { username.value = c; check() } })
const state = ref('')          // '' | checking | ok | bad
const reason = ref('')
const saving = ref(false)
const errorMsg = ref('')
const cooldown = ref(30)
let timer = null

const firstName = computed(() => (authStore.user?.fullName || '').trim().split(/\s+/)[0] || current)
const changed = computed(() => username.value.trim() !== current)

accountApi.get().then(i => { cooldown.value = i.usernameCooldownDays ?? 30 }).catch(() => {})

function check() {
    clearTimeout(timer)
    errorMsg.value = ''
    const u = username.value.trim()
    if (!changed.value) { state.value = ''; return }
    if (!/^[A-Za-z0-9_.]{3,30}$/.test(u)) {
        state.value = 'bad'
        reason.value = tr('js.ChooseUsernameView.usaDe3A30')
        return
    }
    state.value = 'checking'
    timer = setTimeout(async () => {
        try {
            const r = await accountApi.usernameAvailable(u)
            if (username.value.trim() !== u) return
            state.value = r.available ? 'ok' : 'bad'
            reason.value = r.reason || ''
        } catch { state.value = '' }
    }, 400)
}

async function save() {
    if (saving.value || state.value === 'bad' || state.value === 'checking') return
    saving.value = true
    errorMsg.value = ''
    try {
        // Enviar el usuario (aunque no cambie) confirma la elección; no cuenta para el tiempo de espera
        const info = await accountApi.updateProfile({ username: username.value.trim() })
        authStore.user = { ...authStore.user, username: info.username, mustPickUsername: false }
        router.replace(authStore.selectedLanguage ? '/app' : '/app/idioma')
    } catch (e) {
        errorMsg.value = e.message || tr('js.ChooseUsernameView.noSePudoGuardarTu')
    } finally {
        saving.value = false
    }
}

function logout() {
    authStore.logout()
    router.replace('/login')
}
</script>
