<template>
    <!-- Compartir mi perfil: QR para escanear y enlace para copiar -->
    <Teleport to="body">
        <div v-if="open" class="fixed inset-0 z-[120] flex items-end md:items-center justify-center bg-black/60 md:p-4"
            role="dialog" aria-modal="true" aria-labelledby="sp-title" @click.self="$emit('close')" @keydown.esc="$emit('close')">
            <div class="w-full md:max-w-sm bg-gray-800 border-t md:border border-gray-700 md:rounded-2xl overflow-hidden">
                <div class="relative px-5 pt-5 pb-4 bg-gradient-to-b from-turquesa-deep/40 to-transparent text-center">
                    <button type="button" class="absolute top-3 right-3 p-2 rounded-full text-gray-300 hover:bg-black/30"
                        :aria-label="$t('ShareProfileModal.cerrar')" @click="$emit('close')"><X class="w-5 h-5" aria-hidden="true" /></button>
                    <h3 id="sp-title" class="text-lg font-bold">{{ $t('ShareProfileModal.comparteTuPerfil') }}</h3>
                    <p class="text-sm text-gray-400">{{ $t('ShareProfileModal.quienLoEscaneePodraSeguirte') }}</p>
                </div>

                <div class="px-5 pb-5 space-y-4">
                    <div class="flex flex-col items-center gap-3">
                        <div class="bg-white rounded-2xl p-3 shadow-lg">
                            <img v-if="qr" :src="qr" width="208" height="208" class="block w-52 h-52"
                                :alt="$t('ShareProfileModal.codigoQrDelPerfilDe', [username])" />
                            <div v-else class="w-52 h-52" aria-hidden="true"></div>
                        </div>
                        <div class="flex items-center gap-2">
                            <UserAvatar :name="username" :size="32" />
                            <span class="font-bold">@{{ username }}</span>
                        </div>
                    </div>

                    <div>
                        <label for="sp-link" class="sr-only">{{ $t('ShareProfileModal.enlaceDeTuPerfil') }}</label>
                        <div class="flex rounded-lg border border-gray-600 overflow-hidden focus-within:border-turquesa">
                            <input id="sp-link" :value="url" readonly
                                class="flex-1 min-w-0 bg-surface-0 px-3 py-2.5 text-sm text-gray-300 focus:outline-none"
                                @focus="$event.target.select()" />
                            <button type="button" class="shrink-0 inline-flex items-center gap-1.5 px-3 bg-gray-700 hover:bg-gray-600 text-sm font-semibold"
                                :aria-label="copied ? $t('ShareProfileModal.enlaceCopiado') : $t('ShareProfileModal.copiarEnlace')" @click="copy">
                                <component :is="copied ? Check : Copy" class="w-4 h-4" aria-hidden="true" />
                                {{ copied ? $t('ShareProfileModal.copiado') : $t('ShareProfileModal.copiar') }}
                            </button>
                        </div>
                    </div>

                    <button v-if="canShare" type="button"
                        class="w-full inline-flex items-center justify-center gap-2 py-3 rounded-lg bg-turquesa-deep hover:bg-turquesa-deeper font-bold"
                        @click="nativeShare"><Share2 class="w-4 h-4" aria-hidden="true" />{{ $t('ShareProfileModal.compartir') }}</button>
                </div>
            </div>
        </div>
    </Teleport>
</template>

<script setup>
import { computed, ref, watch } from 'vue'
import QRCode from 'qrcode'
import { Check, Copy, Share2, X } from 'lucide-vue-next'
import UserAvatar from '../ui/UserAvatar.vue'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({
    open: { type: Boolean, default: false },
    username: { type: String, required: true },
})
defineEmits(['close'])

const url = computed(() => `${window.location.origin}/app/u/${encodeURIComponent(props.username)}`)
const qr = ref('')
const copied = ref(false)
const canShare = typeof navigator !== 'undefined' && !!navigator.share

watch(() => [props.open, url.value], async ([open]) => {
    if (!open) return
    copied.value = false
    try {
        qr.value = await QRCode.toDataURL(url.value, { width: 416, margin: 1, errorCorrectionLevel: 'M', color: { dark: '#0b1f33', light: '#ffffff' } })
    } catch { qr.value = '' }
}, { immediate: true })

async function copy() {
    try {
        await navigator.clipboard.writeText(url.value)
    } catch {
        const el = document.getElementById('sp-link'); el?.select(); document.execCommand?.('copy')
    }
    copied.value = true
    setTimeout(() => (copied.value = false), 2000)
}

async function nativeShare() {
    try { await navigator.share({ title: tr('js.ShareProfileModal.miPerfilEnTlahtolcalli'), text: tr('js.ShareProfileModal.siguemeEnTlahtolcalli0', [props.username]), url: url.value }) } catch { /* canceló */ }
}
</script>
