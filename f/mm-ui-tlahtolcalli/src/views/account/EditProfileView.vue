<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('EditProfileView.editarPerfil')" show-back history-back back-route="/app/perfil/ajustes" class="pt-6 md:pt-5" />

        <main class="mx-auto pt-0 md:py-2 pb-16 md:pb-20">
            <div v-if="loadingInfo" class="flex justify-center py-16">
                <div class="animate-spin rounded-full h-10 w-10 border-b-2 border-white"></div>
            </div>

            <div v-else class="w-full md:max-w-xl mx-auto space-y-4">
                <!-- Avatar -->
                <div class="flex flex-col items-center">
                    <UserAvatar :name="info.username || profile.username" :size="96" />
                    <p class="text-xs text-gray-400 mt-2">{{ $t('EditProfileView.tuAvatarSeGeneraA') }}</p>
                    <button type="button" class="mt-2 px-4 py-1.5 rounded-lg border-2 border-turquesa text-turquesa text-sm font-bold hover:bg-turquesa/10"
                        @click="framePicker = true">{{ $t('EditProfileView.cambiarMarco') }}</button>
                    <FramePicker :open="framePicker" :username="info.username || profile.username" @close="framePicker = false" />
                </div>

                <!-- ── Perfil ─────────────────────────────────────────────── -->
                <section class="bg-surface-1 rounded-xl p-4 space-y-4">
                    <h2 class="font-bold">{{ $t('EditProfileView.perfil') }}</h2>
                    <div>
                        <label class="lbl">{{ $t('EditProfileView.nombreCompleto') }}</label>
                        <input v-model="profile.fullName" type="text" maxlength="100" class="inp" autocomplete="name" />
                    </div>
                    <div>
                        <label class="lbl">{{ $t('EditProfileView.usuario') }}</label>
                        <input v-model="profile.username" type="text" v-bind="USERNAME_INPUT" class="inp"
                            :disabled="!!info.usernameChangeAvailableAt" autocomplete="username" @input="checkUsername" />
                        <p v-if="info.usernameChangeAvailableAt" class="hint text-gray-400">
                            {{ $t('EditProfileView.podrasCambiarloDeNuevoEl', [fmtDate(info.usernameChangeAvailableAt)]) }}
                        </p>
                        <template v-else>
                            <p v-if="usernameState === 'checking'" class="hint text-gray-400">{{ $t('EditProfileView.revisando') }}</p>
                            <p v-else-if="usernameState === 'ok'" class="hint text-turquesa">{{ $t('EditProfileView.disponible') }}</p>
                            <p v-else-if="usernameState === 'bad'" class="hint text-error">{{ usernameReason }}</p>
                            <p v-if="usernameChanged" class="hint text-gray-400">
                                {{ $t('EditProfileView.despuesDeCambiarloTendrasQue', [info.usernameCooldownDays]) }}
                            </p>
                        </template>
                    </div>
                    <Msg :m="msgs.profile" />
                    <button @click="saveProfile" :disabled="busy.profile || !profileDirty || usernameState === 'bad' || usernameState === 'checking'" class="tl-raise btn">
                        {{ busy.profile ? $t('EditProfileView.guardando') : $t('EditProfileView.guardarPerfil') }}
                    </button>
                </section>

                <!-- ── Correo ─────────────────────────────────────────────── -->
                <section class="bg-surface-1 rounded-xl p-4 space-y-4">
                    <h2 class="font-bold">{{ $t('EditProfileView.correoElectronico') }}</h2>
                    <div class="flex items-center gap-2 flex-wrap">
                        <span class="break-all">{{ info.email }}</span>
                        <span v-if="info.emailVerified" class="chip bg-green-900/40 text-green-300 border-green-700">{{ $t('EditProfileView.verificado') }}</span>
                        <span v-else class="chip bg-yellow-900/30 text-yellow-200 border-yellow-700">{{ $t('EditProfileView.sinVerificar') }}</span>
                        <span v-if="info.googleLinked" class="chip bg-surface-0 text-gray-200 border-gray-600">{{ $t('EditProfileView.googleVinculado') }}</span>
                    </div>

                    <div v-if="info.pendingEmail" class="p-3 rounded-lg border border-line text-sm space-y-2">
                        <p>{{ $t('EditProfileView.cambioPendienteA') }} <b class="break-all">{{ info.pendingEmail }}</b>{{ $t('EditProfileView.abreElEnlaceQueEnviamos') }}</p>
                        <div class="flex gap-4">
                            <button @click="resend" :disabled="busy.email" class="underline hover:text-turquesa disabled:opacity-50">{{ $t('EditProfileView.reenviarEnlace') }}</button>
                            <button @click="cancelChange" :disabled="busy.email" class="underline hover:text-error disabled:opacity-50">{{ $t('EditProfileView.cancelarCambio') }}</button>
                        </div>
                    </div>
                    <button v-else-if="!info.emailVerified" @click="resend" :disabled="busy.email" class="tl-raise btn-outline">
                        {{ $t('EditProfileView.reenviarCorreoDeVerificacion') }}
                    </button>

                    <details class="group" :open="emailFormOpen" @toggle="emailFormOpen = $event.target.open">
                        <summary class="cursor-pointer text-sm text-gray-300 hover:text-white">{{ $t('EditProfileView.cambiarCorreo') }}</summary>
                        <div class="space-y-3 mt-3">
                            <div>
                                <label class="lbl">{{ $t('EditProfileView.nuevoCorreo') }}</label>
                                <input v-model="emailForm.email" type="email" maxlength="150" class="inp" autocomplete="email" />
                            </div>
                            <div>
                                <label class="lbl">{{ confirmLabel }}</label>
                                <input v-model="emailForm.password" :type="info.hasPassword ? 'password' : 'text'" class="inp"
                                    :autocomplete="info.hasPassword ? 'current-password' : 'off'" :placeholder="info.hasPassword ? '' : info.username" />
                            </div>
                            <p class="hint text-gray-400">{{ $t('EditProfileView.tuCorreoActualSeguiraActivo') }}</p>
                            <button @click="changeEmail" :disabled="busy.email || !emailForm.email || !emailForm.password" class="tl-raise btn">
                                {{ busy.email ? $t('EditProfileView.enviando') : $t('EditProfileView.enviarEnlaceAlNuevoCorreo') }}
                            </button>
                        </div>
                    </details>
                    <Msg :m="msgs.email" />
                </section>

                <!-- ── Contraseña ─────────────────────────────────────────── -->
                <section class="bg-surface-1 rounded-xl p-4 space-y-3">
                    <h2 class="font-bold">{{ $t('EditProfileView.contrasena') }}</h2>
                    <p v-if="!info.hasPassword" class="text-sm text-gray-400">
                        {{ $t('EditProfileView.entrasConGoogleCreaUna') }}
                    </p>
                    <div v-if="info.hasPassword">
                        <label class="lbl">{{ $t('EditProfileView.contrasenaActual') }}</label>
                        <input v-model="pwd.current" type="password" class="inp" autocomplete="current-password" />
                    </div>
                    <div>
                        <label class="lbl">{{ $t('EditProfileView.nuevaContrasena') }}</label>
                        <input v-model="pwd.next" type="password" class="inp" autocomplete="new-password" />
                        <p v-if="pwd.next && pwd.next.length < 8" class="hint text-error">{{ $t('EditProfileView.minimo8Caracteres') }}</p>
                    </div>
                    <div>
                        <label class="lbl">{{ $t('EditProfileView.confirmarNuevaContrasena') }}</label>
                        <input v-model="pwd.confirm" type="password" class="inp" autocomplete="new-password" />
                        <p v-if="pwd.confirm && pwd.confirm !== pwd.next" class="hint text-error">{{ $t('EditProfileView.noCoinciden') }}</p>
                    </div>
                    <Msg :m="msgs.password" />
                    <button @click="changePassword"
                        :disabled="busy.password || (info.hasPassword && !pwd.current) || pwd.next.length < 8 || pwd.next !== pwd.confirm" class="tl-raise btn">
                        {{ busy.password ? $t('EditProfileView.guardando') : info.hasPassword ? $t('EditProfileView.cambiarContrasena') : $t('EditProfileView.crearContrasena') }}
                    </button>
                </section>

                <!-- ── Descargar mis datos ────────────────────────────────── -->
                <section class="bg-surface-1 rounded-xl p-4 space-y-3">
                    <h2 class="font-bold">{{ $t('EditProfileView.tusDatos') }}</h2>
                    <p class="text-sm text-gray-400">
                        {{ $t('EditProfileView.descargaEnUnArchivoTodo') }}
                    </p>
                    <Msg :m="msgs.export" />
                    <button @click="downloadData" :disabled="busy.export" class="tl-raise btn-outline inline-flex items-center justify-center gap-2">
                        <Download class="w-4 h-4" aria-hidden="true" />{{ busy.export ? $t('EditProfileView.preparando') : $t('EditProfileView.descargarMisDatos') }}
                    </button>
                </section>

                <!-- ── Eliminar cuenta ────────────────────────────────────── -->
                <section class="rounded-xl p-4 space-y-3 border border-error/50">
                    <h2 class="font-bold text-error">{{ $t('EditProfileView.eliminarCuenta') }}</h2>
                    <p class="text-sm text-gray-400">{{ $t('EditProfileView.seBorranTuProgresoLogros') }}</p>
                    <template v-if="delOpen">
                        <img :src="tochTriste" alt="" class="mx-auto w-24 select-none" draggable="false">
                        <div>
                            <label class="lbl">{{ confirmLabel }}</label>
                            <input v-model="delPassword" :type="info.hasPassword ? 'password' : 'text'" class="inp"
                                :autocomplete="info.hasPassword ? 'current-password' : 'off'" :placeholder="info.hasPassword ? '' : info.username" />
                        </div>
                        <Msg :m="msgs.del" />
                        <div class="flex gap-3">
                            <button @click="delOpen = false; delPassword = ''" class="tl-raise btn-outline flex-1">{{ $t('EditProfileView.cancelar') }}</button>
                            <button @click="deleteAccount" :disabled="busy.del || !delPassword"
                                class="flex-1 bg-error/80 hover:bg-error disabled:opacity-50 text-white font-bold py-3 rounded-lg transition-colors">
                                {{ busy.del ? $t('EditProfileView.eliminando') : $t('EditProfileView.eliminarParaSiempre') }}
                            </button>
                        </div>
                    </template>
                    <button v-else @click="delOpen = true" class="tl-raise btn-outline !border-error/60 !text-error">{{ $t('EditProfileView.eliminarMiCuenta') }}</button>
                </section>

                <Msg :m="msgs.load" />
            </div>
        </main>
    </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted, h, watch } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import { accountApi } from '../../api/apiClient'
import UserAvatar from '../../components/ui/UserAvatar.vue'
import Header from '../../components/layout/vHeader.vue'
import { Download } from 'lucide-vue-next'
import { noSpaces, USERNAME_INPUT } from '../../data/account/username.js'
import { t as tr } from '../../i18n/index.js'
const framePicker = ref(false)
import { dateLocale } from '../../i18n/index.js'
import FramePicker from '../../components/account/FramePicker.vue'
import { toch, TOCH_TRISTE } from '../../data/app/toch.js'

const tochTriste = toch(TOCH_TRISTE)

// Mensaje de éxito o error por sección
const Msg = (props) => props.m?.text
    ? h('div', {
        class: ['p-3 rounded-lg text-sm border', props.m.ok
            ? 'bg-green-900/40 border-green-600 text-green-300'
            : 'bg-error-soft/40 border-error text-error'],
    }, props.m.text)
    : null
Msg.props = ['m']

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

const loadingInfo = ref(true)
const info = ref({})
const profile = reactive({ fullName: '', username: '' })
watch(() => profile.username, (v) => { const c = noSpaces(v); if (c !== v) { profile.username = c; checkUsername() } })
const emailForm = reactive({ email: '', password: '' })
const emailFormOpen = ref(route.query.correo === '1')   // viene del aviso "Cambiar correo"
const pwd = reactive({ current: '', next: '', confirm: '' })
const delOpen = ref(false)
const delPassword = ref('')
const busy = reactive({ profile: false, email: false, password: false, del: false, export: false })
const msgs = reactive({ profile: null, email: null, password: null, del: null, load: null, export: null })

// «Descargar mis datos» (GET /account/export): se arma el archivo en el navegador; no se guarda copia en el teléfono
async function downloadData() {
    busy.export = true
    msgs.export = null
    try {
        const data = await accountApi.exportData()
        const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' })
        const url = URL.createObjectURL(blob)
        const a = document.createElement('a')
        a.href = url
        a.download = `tlahtolcalli-mis-datos-${new Date().toISOString().slice(0, 10)}.json`
        document.body.appendChild(a)
        a.click()
        a.remove()
        setTimeout(() => URL.revokeObjectURL(url), 1000)
        msgs.export = { ok: true, text: tr('js.EditProfileView.listoRevisaTusDescargas') }
    } catch (e) {
        msgs.export = { ok: false, text: e?.message || tr('js.EditProfileView.noSePudoDescargarIntenta') }
    } finally {
        busy.export = false
    }
}

const usernameState = ref('')      // '' | checking | ok | bad
const usernameReason = ref('')
let usernameTimer = null

// Cuentas solo-Google no tienen contraseña: se confirma escribiendo el usuario
const confirmLabel = computed(() => info.value.hasPassword
    ? tr('js.EditProfileView.escribeTuContrasenaParaConfirmar')
    : tr('js.EditProfileView.escribeTuNombreDeUsuario'))

const usernameChanged = computed(() => profile.username.trim() !== info.value.username)
const profileDirty = computed(() =>
    usernameChanged.value || profile.fullName.trim().replace(/\s+/g, ' ') !== info.value.fullName)

const fmtDate = (iso) => new Date(iso).toLocaleDateString(dateLocale(), { day: 'numeric', month: 'long', year: 'numeric' })

function applyInfo(data) {
    info.value = data
    profile.fullName = data.fullName || ''
    profile.username = data.username || ''
    usernameState.value = ''
    authStore.user = {
        ...authStore.user,
        username: data.username, fullName: data.fullName, email: data.email,
        emailVerified: data.emailVerified, pendingEmail: data.pendingEmail,
        hasPassword: data.hasPassword, googleLinked: data.googleLinked, mustPickUsername: data.mustPickUsername,
    }
}

onMounted(async () => {
    try {
        applyInfo(await accountApi.get())
    } catch (e) {
        msgs.load = { ok: false, text: e.message || tr('js.EditProfileView.noSePudoCargarTu') }
    } finally {
        loadingInfo.value = false
    }
})

function checkUsername() {
    clearTimeout(usernameTimer)
    const u = profile.username.trim()
    if (!usernameChanged.value) { usernameState.value = ''; return }
    if (!/^[A-Za-z0-9_.]{3,30}$/.test(u)) {
        usernameState.value = 'bad'
        usernameReason.value = tr('js.EditProfileView.usaDe3A30')
        return
    }
    usernameState.value = 'checking'
    usernameTimer = setTimeout(async () => {
        try {
            const r = await accountApi.usernameAvailable(u)
            if (profile.username.trim() !== u) return
            usernameState.value = r.available ? 'ok' : 'bad'
            usernameReason.value = r.reason || ''
        } catch {
            usernameState.value = ''
        }
    }, 400)
}

async function run(key, fn, okText) {
    busy[key] = true
    msgs[key] = null
    try {
        await fn()
        if (okText) msgs[key] = { ok: true, text: okText }
    } catch (e) {
        msgs[key] = { ok: false, text: e.message || tr('js.EditProfileView.algoSalioMalIntentaDe') }
    } finally {
        busy[key] = false
    }
}

const saveProfile = () => {
    if (!profile.fullName.trim()) { msgs.profile = { ok: false, text: tr('js.EditProfileView.escribeTuNombre') }; return }
    if (usernameChanged.value && !confirm(tr('js.EditProfileView.cambiarTuUsuarioA0', [profile.username.trim(), info.value.usernameCooldownDays]))) return
    return run('profile', async () => {
        applyInfo(await accountApi.updateProfile({
            fullName: profile.fullName.trim(),
            username: usernameChanged.value ? profile.username.trim() : null,
        }))
    }, 'Perfil actualizado.')
}

const resend = () => run('email', () => accountApi.resendVerification(),
    tr('js.EditProfileView.enlaceEnviadoRevisaTuBandeja'))

const cancelChange = () => run('email', async () => applyInfo(await accountApi.cancelEmailChange()),
    tr('js.EditProfileView.cambioDeCorreoCancelado'))

const changeEmail = () => run('email', async () => {
    applyInfo(await accountApi.changeEmail(emailForm.email.trim(), emailForm.password))
    emailForm.email = ''
    emailForm.password = ''
    emailFormOpen.value = false
}, tr('js.EditProfileView.teEnviamosUnEnlaceAl'))

const changePassword = () => run('password', async () => {
    const created = !info.value.hasPassword
    await accountApi.changePassword(pwd.current || null, pwd.next)
    pwd.current = pwd.next = pwd.confirm = ''
    if (created) applyInfo(await accountApi.get())
}, tr('js.EditProfileView.contrasenaGuardada'))

const deleteAccount = () => run('del', async () => {
    await accountApi.remove(delPassword.value)
    authStore.logout()
    router.replace('/login')
})
</script>

<style scoped>
.lbl { @apply block text-sm font-medium mb-1 text-gray-300; }
.inp { @apply w-full bg-surface-0 border border-gray-600 rounded-lg px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:border-turquesa transition-colors disabled:opacity-50; }
.hint { @apply mt-1 text-xs; }
.btn { @apply w-full bg-turquesa-deep hover:bg-turquesa-deeper disabled:opacity-50 text-white font-bold py-3 rounded-lg transition-colors; }
.btn-outline { @apply w-full border border-gray-600 hover:border-turquesa text-white font-bold py-3 rounded-lg transition-colors disabled:opacity-50; }
.chip { @apply text-xs px-2 py-0.5 rounded-full border; }
</style>
