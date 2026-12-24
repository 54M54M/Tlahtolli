<template>
    <div class="flex flex-col items-center justify-center bg-surface-0 text-white p-4"
        :class="embedded ? 'py-6' : 'min-h-screen'">
        <div class="w-full max-w-md bg-surface-6 rounded-lg p-8 shadow-lg">

            <!-- Tabs -->
            <div class="flex mb-6 bg-surface-0 rounded-lg p-1">
                <button @click="switchTab('login')"
                    :class="activeTab === 'login' ? 'bg-turquesa-deep text-white' : 'text-gray-400 hover:text-white'"
                    class="tl-flat flex-1 py-2 rounded-md text-sm font-semibold transition-colors">
                    {{ $t('LoginView.iniciarSesion') }}
                </button>
                <button @click="switchTab('register')"
                    :class="activeTab === 'register' ? 'bg-turquesa-deep text-white' : 'text-gray-400 hover:text-white'"
                    class="tl-flat flex-1 py-2 rounded-md text-sm font-semibold transition-colors">
                    {{ $t('LoginView.registrarse') }}
                </button>
            </div>

            <!-- Olvidé mi contraseña -->
            <div v-if="activeTab === 'login' && forgot" class="space-y-4">
                <div>
                    <h2 class="text-xl font-bold">{{ $t('LoginView.recuperaTuCuenta') }}</h2>
                    <p class="text-sm text-gray-400 mt-1">{{ $t('LoginView.escribeTuUsuarioOTu') }}</p>
                </div>
                <template v-if="!forgotSent">
                    <div>
                        <label class="block text-sm font-medium mb-1 text-gray-300">{{ $t('LoginView.usuarioOCorreo') }}</label>
                        <input v-model="forgotId" type="text" :placeholder="$t('LoginView.miUsuarioOCorreoEjemplo')" autocomplete="username"
                            class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors"
                            @keyup.enter="sendForgot" />
                    </div>
                    <div v-if="errorMsg" class="p-3 bg-error-soft/40 border border-error rounded-lg text-error text-sm">
                        {{ errorMsg }}
                    </div>
                    <button @click="sendForgot" :disabled="loading"
                        class="w-full bg-turquesa-deep hover:bg-turquesa-deeper disabled:opacity-50 text-white font-bold py-3 px-4 rounded-lg transition-colors">
                        {{ loading ? $t('LoginView.enviando') : $t('LoginView.enviarmeElEnlace') }}
                    </button>
                </template>
                <div v-else class="p-4 bg-turquesa/10 border border-turquesa/40 rounded-lg text-sm text-gray-200 space-y-2">
                    <p class="font-semibold text-turquesa">{{ $t('LoginView.revisaTuCorreo') }}</p>
                    <p>{{ $t('LoginView.siHayUnaCuentaCon') }}</p>
                    <p class="text-gray-400">{{ $t('LoginView.siEntrasteConGoogleTambien') }} <b>{{ $t('LoginView.continuarConGoogle') }}</b>.</p>
                </div>
                <button @click="closeForgot" class="w-full text-sm text-gray-400 hover:text-white font-semibold py-1">
                    {{ $t('LoginView.volverAIniciarSesion') }}
                </button>
            </div>

            <!-- Login -->
            <div v-else-if="activeTab === 'login'" class="space-y-4">
                <div class="flex justify-center">
                    <AvatarStage :name="username" :size="72" />
                </div>
                <!-- form + name/autocomplete: los gestores de contraseñas reconocen el inicio de sesión (Enter = submit) -->
                <form class="space-y-4" novalidate @submit.prevent="login">
                <div>
                    <label class="block text-sm font-medium mb-1 text-gray-300" for="login-user">{{ $t('LoginView.usuario') }}</label>
                    <input id="login-user" ref="userInput" v-model="username" type="text" name="username" autocomplete="username"
                        :placeholder="$t('LoginView.miUsuario')" v-bind="USERNAME_INPUT"
                        class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors" />
                </div>
                <div>
                    <label class="block text-sm font-medium mb-1 text-gray-300" for="login-pass">{{ $t('LoginView.contrasena') }}</label>
                    <div class="relative">
                        <input id="login-pass" ref="passInput" v-model="password" :type="showPassword ? 'text' : 'password'"
                            name="password" autocomplete="current-password" placeholder="••••••••"
                            class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 pr-11 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors" />
                        <button type="button" @click="showPassword = !showPassword"
                            class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-white transition-colors">
                            <svg v-if="!showPassword" xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" /><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.477 0 8.268 2.943 9.542 7-1.274 4.057-5.065 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" /></svg>
                            <svg v-else xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13.875 18.825A10.05 10.05 0 0112 19c-4.477 0-8.268-2.943-9.542-7a9.97 9.97 0 012.163-3.592M6.53 6.533A9.956 9.956 0 0112 5c4.477 0 8.268 2.943 9.542 7a9.97 9.97 0 01-1.357 2.56M6.53 6.533L3 3m3.53 3.533l11.94 11.934M15.47 15.47A3 3 0 019.17 9.17" /></svg>
                        </button>
                    </div>
                    <div class="text-right mt-2">
                        <button type="button" @click="openForgot(username)"
                            class="text-sm text-turquesa hover:underline font-semibold">{{ $t('LoginView.olvidasteTuContrasena') }}</button>
                    </div>
                </div>

                <div v-if="errorMsg" class="p-3 bg-error-soft/40 border border-error rounded-lg text-error text-sm">
                    {{ errorMsg }}
                </div>

                <button type="submit" :disabled="loading"
                    class="w-full bg-turquesa-deep hover:bg-turquesa-deeper disabled:opacity-50 text-white font-bold py-3 px-4 rounded-lg transition-colors">
                    {{ loading ? $t('LoginView.entrando') : $t('LoginView.iniciarSesion') }}
                </button>
                </form>

                <!-- Continuar con Google -->
                <div class="flex items-center gap-3 text-xs text-gray-400" v-if="googleEnabled">
                    <span class="flex-1 h-px bg-gray-600"></span>o<span class="flex-1 h-px bg-gray-600"></span>
                </div>
                <GoogleButton text="signin_with" @credential="loginGoogle" />

                <!-- Credenciales demo
                <div class="p-4 bg-surface-0 rounded-lg border border-gray-700">
                    <p class="text-xs text-gray-400 font-semibold mb-2 uppercase tracking-wide">Cuenta de demostración</p>
                    <div class="flex items-center gap-3">
                        <UserAvatar name="tetecuhtli" :size="40" plain />
                        <div class="flex-1">
                            <p class="text-sm font-bold text-white">UserDemo</p>
                            <p class="text-xs text-gray-400">Usuario: <span class="text-gray-300">tetecuhtli</span></p>
                            <p class="text-xs text-gray-400">Contraseña: <span class="text-gray-300">demo1234</span></p>
                        </div>
                        <button @click="fillDemo"
                            class="text-xs bg-gray-700 hover:bg-gray-600 px-2 py-1 rounded transition-colors text-gray-300">
                            Usar
                        </button>
                    </div>
                </div>
                -->
            </div>

            <!-- Register -->
            <div v-else class="space-y-4">
                <div class="flex flex-col items-center gap-2">
                    <AvatarStage :name="newUsername" :size="72" />
                    <p class="text-xs text-gray-400">
                        {{ newUsername.trim() ? $t('LoginView.esteSeraTuAvatar') : $t('LoginView.escribeTuUsuarioParaVer') }}
                    </p>
                </div>
                <div>
                    <label class="block text-sm font-medium mb-1 text-gray-300">{{ $t('LoginView.usuario') }} <span class="text-error">*</span></label>
                    <input v-model="newUsername" type="text" :placeholder="$t('LoginView.miUsuario')" v-bind="USERNAME_INPUT"
                        class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors"
                        @keyup.enter="register" />
                </div>
                <div class="flex gap-3">
                    <div class="flex-1">
                        <label class="block text-sm font-medium mb-1 text-gray-300">{{ $t('LoginView.nombreS') }} <span class="text-error">*</span></label>
                        <input v-model="newFirstName" type="text" :placeholder="$t('LoginView.jose')"
                            class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors"
                            @keyup.enter="register" />
                    </div>
                    <div class="flex-1">
                        <label class="block text-sm font-medium mb-1 text-gray-300">{{ $t('LoginView.apellidoS') }} <span class="text-error">*</span></label>
                        <input v-model="newLastName" type="text" :placeholder="$t('LoginView.perez')"
                            class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors"
                            @keyup.enter="register" />
                    </div>
                </div>
                <div>
                    <label class="block text-sm font-medium mb-1 text-gray-300">{{ $t('LoginView.correoElectronico') }} <span class="text-error">*</span></label>
                    <input v-model="newEmail" type="email" :placeholder="$t('LoginView.correoEjemploCom')"
                        class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors"
                        @keyup.enter="register" />
                </div>
                <div>
                    <label class="block text-sm font-medium mb-1 text-gray-300">{{ $t('LoginView.contrasena') }} <span class="text-error">*</span></label>
                    <div class="relative">
                        <input v-model="newPassword" :type="showNewPassword ? 'text' : 'password'" placeholder="••••••••"
                            class="w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 pr-11 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors"
                            @keyup.enter="register" />
                        <button type="button" @click="showNewPassword = !showNewPassword"
                            class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-white transition-colors">
                            <svg v-if="!showNewPassword" xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" /><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.477 0 8.268 2.943 9.542 7-1.274 4.057-5.065 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" /></svg>
                            <svg v-else xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13.875 18.825A10.05 10.05 0 0112 19c-4.477 0-8.268-2.943-9.542-7a9.97 9.97 0 012.163-3.592M6.53 6.533A9.956 9.956 0 0112 5c4.477 0 8.268 2.943 9.542 7a9.97 9.97 0 01-1.357 2.56M6.53 6.533L3 3m3.53 3.533l11.94 11.934M15.47 15.47A3 3 0 019.17 9.17" /></svg>
                        </button>
                    </div>
                    <p v-if="newPassword && newPassword.length < 8" class="mt-1 text-xs text-error">{{ $t('LoginView.minimo8Caracteres') }}</p>
                </div>
                <div>
                    <label class="block text-sm font-medium mb-1 text-gray-300">{{ $t('LoginView.confirmarContrasena') }} <span class="text-error">*</span></label>
                    <div class="relative">
                        <input v-model="confirmPassword" :type="showConfirmPassword ? 'text' : 'password'" placeholder="••••••••"
                            :class="confirmPassword ? (passwordMatch ? 'border-turquesa' : 'border-error') : 'border-gray-600'"
                            class="w-full bg-surface-0 border rounded-lg px-4 py-3 pr-11 text-white placeholder-gray-500 focus:outline-none transition-colors"
                            @keyup.enter="register" />
                        <button type="button" @click="showConfirmPassword = !showConfirmPassword"
                            class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-white transition-colors">
                            <svg v-if="!showConfirmPassword" xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" /><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.477 0 8.268 2.943 9.542 7-1.274 4.057-5.065 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" /></svg>
                            <svg v-else xmlns="http://www.w3.org/2000/svg" class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13.875 18.825A10.05 10.05 0 0112 19c-4.477 0-8.268-2.943-9.542-7a9.97 9.97 0 012.163-3.592M6.53 6.533A9.956 9.956 0 0112 5c4.477 0 8.268 2.943 9.542 7a9.97 9.97 0 01-1.357 2.56M6.53 6.533L3 3m3.53 3.533l11.94 11.934M15.47 15.47A3 3 0 019.17 9.17" /></svg>
                        </button>
                    </div>
                    <p v-if="confirmPassword && !passwordMatch" class="mt-1 text-xs text-error">{{ $t('LoginView.lasContrasenasNoCoinciden') }}</p>
                    <p v-if="confirmPassword && passwordMatch" class="mt-1 text-xs text-turquesa">{{ $t('LoginView.lasContrasenasCoinciden') }}</p>
                </div>

                <div v-if="errorMsg" class="p-3 bg-error-soft/40 border border-error rounded-lg text-error text-sm">
                    {{ errorMsg }}
                    <button v-if="accountExists" type="button" @click="recoverFromRegister"
                        class="block mt-2 text-turquesa font-semibold hover:underline">{{ $t('LoginView.recuperarMiContrasena') }}</button>
                </div>

                <p class="text-xs text-gray-400 text-center">
                    {{ $t('LoginView.alCrearTuCuentaAceptas') }}
                    <a href="/terminos" target="_blank" rel="noopener" class="text-turquesa hover:underline">{{ $t('LoginView.terminos') }}</a>
                    {{ $t('LoginView.yEl') }}
                    <a href="/privacidad" target="_blank" rel="noopener" class="text-turquesa hover:underline">{{ $t('LoginView.avisoDePrivacidad') }}</a>.
                </p>

                <button @click="register" :disabled="loading"
                    class="w-full bg-turquesa-deep hover:bg-turquesa-deeper disabled:opacity-50 text-white font-bold py-3 px-4 rounded-lg transition-colors">
                    {{ loading ? $t('LoginView.creandoCuenta') : $t('LoginView.crearCuenta') }}
                </button>

                <!-- Continuar con Google -->
                <div class="flex items-center gap-3 text-xs text-gray-400" v-if="googleEnabled">
                    <span class="flex-1 h-px bg-gray-600"></span>o<span class="flex-1 h-px bg-gray-600"></span>
                </div>
                <GoogleButton text="signup_with" @credential="loginGoogle" />
            </div>
        </div>
      <p class="mt-3 text-sm text-ink-muted">
        {{ $t('LoginView.aprendeLenguasOriginariasDeMexico') }}
      </p>
    </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useAuthStore } from '../../stores/auth'
import { usersApi, authApi } from '../../api/apiClient'
import { useRouter } from 'vue-router'
import UserAvatar from '../../components/ui/UserAvatar.vue'
import AvatarStage from '../../components/account/AvatarStage.vue'
import GoogleButton from '../../components/account/GoogleButton.vue'
import { noSpaces, USERNAME_INPUT } from '../../data/account/username.js'
import { t as tr } from '../../i18n/index.js'
import { lang } from '../../i18n/index.js'

const authStore = useAuthStore()
const router = useRouter()

// En el modal de la landing (?auth=login | ?auth=register) la pestaña viene de la URL
const props = defineProps({
    embedded: { type: Boolean, default: false },
    tab: { type: String, default: 'login' },
})
const emit = defineEmits(['tab-change'])

const activeTab = ref(props.tab === 'register' ? 'register' : 'login')
watch(() => props.tab, (t) => { activeTab.value = t === 'register' ? 'register' : 'login' })
const loading = ref(false)
const errorMsg = ref('')

// Login
const username = ref('')
const password = ref('')
const userInput = ref(null)
const passInput = ref(null)

// Register
const newUsername = ref('')
// El usuario no lleva espacios (se quitan al escribir o pegar)
watch(username, (v) => { const c = noSpaces(v); if (c !== v) username.value = c })
watch(newUsername, (v) => { const c = noSpaces(v); if (c !== v) newUsername.value = c })
const newFirstName = ref('')
const newLastName = ref('')
const newEmail = ref('')
const newPassword = ref('')
const confirmPassword = ref('')

const showPassword = ref(false)
const showNewPassword = ref(false)
const showConfirmPassword = ref(false)

const passwordMatch = computed(() => newPassword.value === confirmPassword.value)

// ── Olvidé mi contraseña ───────────────────────────────────────────────────
const forgot = ref(false)
const forgotId = ref('')
const forgotSent = ref(false)
const accountExists = computed(() => activeTab.value === 'register' && /ya (está en uso|hay una cuenta)/i.test(errorMsg.value))

const openForgot = (prefill = '') => {
    forgot.value = true
    forgotSent.value = false
    forgotId.value = prefill || ''
    errorMsg.value = ''
}
const closeForgot = () => {
    forgot.value = false
    forgotSent.value = false
    errorMsg.value = ''
}
const recoverFromRegister = () => {
    const id = /correo/i.test(errorMsg.value) ? newEmail.value.trim() : newUsername.value.trim()
    switchTab('login')
    openForgot(id)
}
const sendForgot = async () => {
    if (!forgotId.value.trim()) {
        errorMsg.value = tr('js.LoginView.escribeTuUsuarioOTu')
        return
    }
    loading.value = true
    errorMsg.value = ''
    try {
        await authApi.forgotPassword(forgotId.value.trim())
        forgotSent.value = true
    } catch (err) {
        errorMsg.value = err.message || tr('js.LoginView.noSePudoEnviarEl')
    } finally {
        loading.value = false
    }
}

const DEMO_USERNAME = 'tetecuhtli'
const DEMO_PASSWORD = 'demo1234'

const fillDemo = () => {
    username.value = DEMO_USERNAME
    password.value = DEMO_PASSWORD
    errorMsg.value = ''
}

const login = async () => {
    // Autollenado del navegador sin evento input: v-model sigue vacío aunque la caja tenga el valor
    if (!username.value && userInput.value?.value) username.value = userInput.value.value
    if (!password.value && passInput.value?.value) password.value = passInput.value.value
    if (!username.value || !password.value) {
        errorMsg.value = tr('js.LoginView.porFavorIngresaUsuarioY')
        return
    }
    loading.value = true
    errorMsg.value = ''
    try {
        await authStore.login(username.value, password.value)
        // Usuario con idioma previo → home; sin idioma (nuevo) → selector
        router.push(authStore.selectedLanguage ? '/app' : '/app/idioma')
    } catch (err) {
        errorMsg.value = err.message || tr('js.LoginView.usuarioOContrasenaIncorrectos')
    } finally {
        loading.value = false
    }
}

const register = async () => {
    if (!newUsername.value || !newFirstName.value || !newLastName.value || !newEmail.value || !newPassword.value || !confirmPassword.value) {
        errorMsg.value = tr('js.LoginView.porFavorCompletaTodosLos')
        return
    }
    if (!/^[A-Za-z0-9_.]{3,30}$/.test(newUsername.value.trim())) {
        errorMsg.value = tr('js.LoginView.elUsuarioDebeTenerDe')
        return
    }
    if (newPassword.value.length < 8) {
        errorMsg.value = tr('js.LoginView.laContrasenaDebeTenerAl')
        return
    }
    if (newPassword.value !== confirmPassword.value) {
        errorMsg.value = tr('js.LoginView.lasContrasenasNoCoinciden')
        return
    }
    loading.value = true
    errorMsg.value = ''
    try {
        await usersApi.create({ username: newUsername.value.trim(), fullName: `${newFirstName.value.trim()} ${newLastName.value.trim()}`, email: newEmail.value.trim(), password: newPassword.value, currentLang: null, uiLang: lang() })
        await authStore.login(newUsername.value, newPassword.value)
        router.push('/app/idioma')
    } catch (err) {
        errorMsg.value = err.message || tr('js.LoginView.noSePudoCrearLa')
    } finally {
        loading.value = false
    }
}

// ── Google ─────────────────────────────────────────────────────────────────
const googleEnabled = !!import.meta.env.VITE_GOOGLE_CLIENT_ID

const loginGoogle = async (credential) => {
    loading.value = true
    errorMsg.value = ''
    try {
        await authStore.loginWithGoogle(credential)
        // Cuenta nueva → elegir usuario; luego idioma
        if (authStore.user?.mustPickUsername) router.push('/app/elegir-usuario')
        else router.push(authStore.selectedLanguage ? '/app' : '/app/idioma')
    } catch (err) {
        errorMsg.value = err.message || tr('js.LoginView.noSePudoEntrarCon')
    } finally {
        loading.value = false
    }
}

// Limpiar error al cambiar de tab
const switchTab = (tab) => {
    if (activeTab.value === tab) return
    activeTab.value = tab
    forgot.value = false
    errorMsg.value = ''
    emit('tab-change', tab)
}

onMounted(() => {
    if (authStore.user && !authStore.isNewUser && authStore.selectedLanguage) {
        router.push('/app')
    }
})
</script>
