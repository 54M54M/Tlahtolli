<template>
    <!-- Elegir el marco del perfil (Editar perfil y «Cambiar marco» del perfil). Los bloqueados dicen cómo se consiguen. -->
    <Teleport to="body">
        <div v-if="open" class="fixed inset-0 z-[60] bg-black/60 flex items-end md:items-center justify-center" @click.self="$emit('close')">
            <div class="bg-surface-1 text-white w-full md:max-w-md max-h-[92vh] overflow-y-auto rounded-t-2xl md:rounded-2xl p-5 pb-[max(1.25rem,env(safe-area-inset-bottom))]"
                role="dialog" aria-modal="true" :aria-label="$t('FramePicker.marcoDelPerfil')">

                <div class="flex items-center gap-3 mb-4">
                    <UserAvatar :name="username" :size="76" :frame="previewId === 'none' ? null : previewId" />
                    <div class="flex-1 min-w-0">
                        <p class="text-lg font-extrabold">{{ $t('FramePicker.marcoDelPerfil') }}</p>
                        <p class="text-xs text-gray-400">{{ $t('FramePicker.seVeEnTuPerfil') }}</p>
                    </div>
                    <button type="button" class="text-gray-400 hover:text-white text-xl leading-none px-1" :aria-label="$t('FramePicker.cerrar')" @click="$emit('close')">✕</button>
                </div>

                <div v-if="loading" class="flex justify-center py-10">
                    <div class="animate-spin rounded-full h-9 w-9 border-b-2 border-white"></div>
                </div>
                <p v-else-if="error" class="text-sm text-error py-6 text-center">{{ error }}</p>

                <template v-else>
                    <div class="grid grid-cols-2 gap-1 p-1 rounded-xl bg-surface-0 mb-3 text-sm font-semibold">
                        <button type="button" class="py-2 rounded-lg" :class="tab === 'all' ? 'bg-surface-2 text-white' : 'text-gray-400'"
                            @click="tab = 'all'">{{ $t('FramePicker.todos0', [frames.length]) }}</button>
                        <button type="button" class="py-2 rounded-lg" :class="tab === 'mine' ? 'bg-surface-2 text-white' : 'text-gray-400'"
                            @click="tab = 'mine'">{{ $t('FramePicker.tuyos0', [ownedCount]) }}</button>
                    </div>

                    <div class="grid grid-cols-3 gap-2">
                        <button v-for="f in shown" :key="f.id" type="button" @click="pick(f)"
                            class="relative rounded-xl p-2 pt-6 flex flex-col items-center text-center border-2 transition-colors"
                            :class="cardClass(f)" :aria-pressed="previewId === f.id">
                            <span v-if="f.kind !== 'base'" class="absolute top-1.5 left-1.5 text-[9px] font-extrabold px-1.5 py-0.5 rounded uppercase"
                                :class="KIND_STYLE[f.kind]">{{ kindLabel(f) }}</span>
                            <span v-if="previewId === f.id && f.owned" class="absolute top-1.5 right-1.5 w-5 h-5 rounded-full bg-turquesa text-surface-0 text-xs font-black flex items-center justify-center" aria-hidden="true">✓</span>
                            <span v-else-if="!f.owned" class="absolute top-1.5 right-1.5 text-gray-400" aria-hidden="true">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>
                            </span>
                            <span :class="{ 'opacity-40': !f.owned }">
                                <UserAvatar :name="username" :size="60" :frame="f.id === 'none' ? null : f.id" />
                            </span>
                            <span class="text-[12px] font-bold mt-1 leading-tight">{{ $t(`frames.${f.id}.nombre`) }}</span>
                            <span class="text-[10px] leading-tight mt-0.5" :class="f.owned ? 'text-turquesa' : 'text-gray-400'">{{ status(f) }}</span>
                        </button>
                    </div>

                    <!-- Bloqueado: cómo se consigue -->
                    <div v-if="preview && !preview.owned" class="mt-4 rounded-xl bg-surface-0 p-4" role="status">
                        <p class="font-bold">{{ $t(`frames.${preview.id}.nombre`) }}</p>
                        <p class="text-sm text-gray-300 mt-1">{{ $t(`frames.${preview.id}.como`, [preview.goal ?? '', preview.price ?? '']) }}</p>
                        <div v-if="preview.goal && preview.available !== false" class="mt-3">
                            <div class="flex justify-between text-xs text-gray-400 mb-1">
                                <span>{{ $t('FramePicker.avance') }}</span><span>{{ $t('FramePicker.avance0De1', [preview.progress ?? 0, preview.goal]) }}</span>
                            </div>
                            <div class="h-2 rounded-full bg-surface-2 overflow-hidden">
                                <div class="h-full bg-cempasuchil rounded-full" :style="{ width: `${Math.round(100 * (preview.progress ?? 0) / preview.goal)}%` }"></div>
                            </div>
                        </div>
                        <button v-if="preview.kind === 'tianquiz'" type="button" :disabled="busy || tomin < preview.price"
                            class="mt-3 w-full py-2.5 rounded-lg font-extrabold bg-turquesa-deep hover:bg-turquesa-deeper text-white disabled:bg-line disabled:text-stone-500"
                            @click="buy(preview)">{{ $t('FramePicker.comprarPor0', [preview.price]) }}</button>
                        <p v-if="preview.kind === 'tianquiz'" class="text-xs text-gray-400 mt-2 text-center">{{ $t('FramePicker.tienes0', [tomin]) }}</p>
                        <router-link v-if="preview.kind === 'support' || preview.kind === 'plus'" to="/app/tianquiz#apoyo"
                            class="mt-3 block w-full py-2.5 rounded-lg font-extrabold text-center bg-surface-2 hover:bg-surface-3" @click="$emit('close')">
                            {{ $t('FramePicker.verComoApoyar') }}</router-link>
                    </div>

                    <p v-if="msg" class="text-sm mt-3 text-center" :class="msgOk ? 'text-turquesa' : 'text-error'">{{ msg }}</p>

                    <button type="button" :disabled="busy || !preview || !preview.owned || previewId === selected"
                        class="mt-4 w-full py-3 rounded-xl font-extrabold bg-turquesa-deep hover:bg-turquesa-deeper text-white disabled:bg-line disabled:text-stone-500"
                        @click="use">{{ previewId === 'none' ? $t('FramePicker.quitarMarco') : $t('FramePicker.usarMarco0', [$t(`frames.${previewId}.nombre`)]) }}</button>
                </template>
            </div>
        </div>
    </Teleport>
</template>

<script setup>
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import UserAvatar from '../ui/UserAvatar.vue'
import { framesApi } from '../../api/apiClient.js'
import { rememberFrame } from '../../data/account/frames.js'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({
    open: { type: Boolean, default: false },
    username: { type: String, default: '' },
})
const emit = defineEmits(['close', 'changed'])

const KIND_STYLE = {
    logro: 'bg-turquesa/20 text-turquesa',
    tianquiz: 'bg-barro/25 text-[#e0a96d]',
    evento: 'bg-cempasuchil/20 text-cempasuchil',
    support: 'bg-[#e0607e]/20 text-[#ff9db3]',
    plus: 'bg-[#f2c14e]/20 text-[#f2c14e]',
}

const loading = ref(false)
const error = ref('')
const frames = ref([])
const selected = ref('none')
const previewId = ref('none')
const tomin = ref(0)
const tab = ref('all')
const busy = ref(false)
const msg = ref('')
const msgOk = ref(true)

const ownedCount = computed(() => frames.value.filter((f) => f.owned).length)
const shown = computed(() => (tab.value === 'mine' ? frames.value.filter((f) => f.owned) : frames.value))
const preview = computed(() => frames.value.find((f) => f.id === previewId.value) || null)

// Esc cierra la hoja, igual que «Más» y Energía
function onKey(e) { if (e.key === 'Escape') emit('close') }
watch(() => props.open, (open) => {
    if (open) { load(); document.addEventListener('keydown', onKey) }
    else document.removeEventListener('keydown', onKey)
}, { immediate: true })
onBeforeUnmount(() => document.removeEventListener('keydown', onKey))

function apply(data) {
    frames.value = data?.frames || []
    selected.value = data?.selected || 'none'
    tomin.value = data?.tomin ?? 0
    // La insignia del perfil se guarda en memoria: aquí se actualiza si el plan cambió (p. ej. de Support a Plus)
    if (data?.plan) rememberFrame(props.username, { plan: data.plan, badges: data.badges || [] })
}

async function load() {
    loading.value = true
    error.value = ''
    msg.value = ''
    try {
        apply(await framesApi.catalog())
        previewId.value = selected.value
    } catch (e) {
        error.value = e?.message || tr('js.FramePicker.noSePudieronCargar')
    } finally {
        loading.value = false
    }
}

function kindLabel(f) {
    if (f.kind === 'evento') return tr('js.FramePicker.tipo_evento')
    if (f.kind === 'support') return 'Support'
    if (f.kind === 'plus') return 'Plus'
    return tr(`js.FramePicker.tipo_${f.kind}`)
}

function status(f) {
    if (f.id === selected.value) return tr('js.FramePicker.elegido')
    if (f.owned) return tr('js.FramePicker.disponible')
    if (f.kind === 'evento' && !f.available) return tr(`js.FramePicker.fecha_${f.id}`)
    if (f.goal) return tr('js.FramePicker.avance0De1', [f.progress ?? 0, f.goal])
    if (f.kind === 'tianquiz') return tr('js.FramePicker.precio0Tomin', [f.price])
    return tr(`js.FramePicker.como_${f.kind}`)
}

function cardClass(f) {
    if (previewId.value === f.id) return f.owned ? 'bg-turquesa/15 border-turquesa' : 'bg-gray-800/60 border-gray-500 border-dashed'
    return f.owned ? 'bg-gray-800 border-transparent' : 'bg-gray-800/60 border-dashed border-gray-600'
}

function pick(f) {
    previewId.value = f.id
    msg.value = ''
}

async function use() {
    busy.value = true
    msg.value = ''
    try {
        apply(await framesApi.select(previewId.value))
        rememberFrame(props.username, { frame: selected.value === 'none' ? null : selected.value })
        emit('changed', selected.value)
        emit('close')
    } catch (e) {
        msgOk.value = false
        msg.value = e?.message || tr('js.FramePicker.noSePudoCambiar')
    } finally {
        busy.value = false
    }
}

async function buy(f) {
    busy.value = true
    msg.value = ''
    try {
        apply(await framesApi.buy(f.id))
        msgOk.value = true
        msg.value = tr('js.FramePicker.yaEsTuyo')
    } catch (e) {
        msgOk.value = false
        msg.value = e?.message || tr('js.FramePicker.noSePudoComprar')
    } finally {
        busy.value = false
    }
}
</script>
