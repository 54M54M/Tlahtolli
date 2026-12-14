<template>
    <!-- Reportar un perfil: llega al correo del proyecto como [Reportar] Perfil · @usuario -->
    <Teleport to="body">
        <div v-if="open" class="fixed inset-0 z-[120] flex items-end md:items-center justify-center bg-black/60 md:p-4"
            role="dialog" aria-modal="true" aria-labelledby="pr-title" @keydown.esc="$emit('close')">
            <div class="w-full md:max-w-md bg-gray-800 border-t md:border border-gray-700 md:rounded-2xl p-5">
                <h3 id="pr-title" class="text-lg font-bold mb-1">{{ $t('ProfileReportModal.reportarA0', [username]) }}</h3>
                <p class="text-sm text-gray-400 mb-4">{{ $t('ProfileReportModal.loRevisamosNosotrosLaOtra') }}</p>

                <fieldset class="space-y-2 mb-4">
                    <legend class="sr-only">{{ $t('ProfileReportModal.motivos') }}</legend>
                    <label v-for="r in REASONS" :key="r" class="flex items-center gap-3 rounded-lg border border-gray-700 px-3 py-2.5 cursor-pointer has-[:checked]:border-turquesa">
                        <input v-model="reasons" type="checkbox" :value="r" class="accent-turquesa w-4 h-4" />
                        <span class="text-sm">{{ r }}</span>
                    </label>
                </fieldset>
                <label for="pr-comment" class="text-xs text-gray-400">{{ $t('ProfileReportModal.comentarioOpcional') }}</label>
                <textarea id="pr-comment" v-model="comment" maxlength="1000" rows="3"
                    class="w-full mt-1 bg-surface-0 border border-gray-600 rounded-lg p-2 text-sm focus:outline-none focus:border-turquesa"></textarea>

                <p v-if="msg" class="text-sm mt-2" :class="sent ? 'text-turquesa' : 'text-error'" role="status">{{ msg }}</p>

                <!-- Ya reportado: ofrece bloquearlo en un clic (deja de verte y de seguirte) -->
                <div v-if="sent && !blocked" class="mt-4 rounded-lg border border-gray-700 p-3">
                    <p class="text-xs text-gray-400 mb-2">{{ $t('ProfileReportModal.siLoBloqueasDejaranDe') }}</p>
                    <button type="button" :disabled="blocking"
                        class="w-full inline-flex items-center justify-center gap-2 py-2.5 rounded-lg border border-error/60 text-error hover:bg-error/10 font-semibold disabled:opacity-50"
                        @click="block">
                        <Ban class="w-4 h-4" aria-hidden="true" />{{ blocking ? $t('ProfileReportModal.bloqueando') : $t('ProfileReportModal.quieresBloquearAlUsuario') }}
                    </button>
                </div>
                <p v-if="blocked" class="text-sm mt-2 text-turquesa" role="status">{{ $t('ProfileReportModal.bloqueasteA0', [username]) }}</p>

                <div class="grid grid-cols-2 gap-3 mt-4">
                    <button type="button" class="py-3 rounded-lg bg-gray-700 hover:bg-gray-600 font-semibold" :class="{ 'col-span-2': sent }"
                        @click="$emit('close')">
                        {{ sent ? $t('ProfileReportModal.cerrar') : $t('ProfileReportModal.cancelar') }}
                    </button>
                    <button v-if="!sent" type="button" :disabled="busy || (!reasons.length && !comment.trim())"
                        class="py-3 rounded-lg bg-error-deep hover:bg-error-deep/90 font-semibold disabled:opacity-50" @click="send">
                        {{ busy ? $t('ProfileReportModal.enviando') : $t('ProfileReportModal.reportar') }}
                    </button>
                </div>
            </div>
        </div>
    </Teleport>
</template>

<script setup>
import { ref, watch } from 'vue'
import { Ban } from 'lucide-vue-next'
import { profilesApi } from '../../api/apiClient.js'
import { VERSION_LABEL } from '../../version.js'
import { t as tr } from '../../i18n/index.js'

const REASONS = ['Usuario ofensivo', tr('js.ProfileReportModal.seHacePasarPorOtra'), 'Spam o publicidad', 'Otro']

const props = defineProps({
    open: { type: Boolean, default: false },
    username: { type: String, required: true },
})
const emit = defineEmits(['close', 'blocked'])

const reasons = ref([])
const comment = ref('')
const busy = ref(false)
const sent = ref(false)
const msg = ref('')
const blocking = ref(false)
const blocked = ref(false)

async function block() {
    blocking.value = true
    try {
        await profilesApi.block(props.username)
        blocked.value = true
        emit('blocked')
    } catch (e) {
        msg.value = e?.message || tr('js.ProfileReportModal.noSePudoBloquearIntenta')
    } finally {
        blocking.value = false
    }
}

watch(() => props.open, (v) => { if (v) { reasons.value = []; comment.value = ''; sent.value = false; msg.value = ''; blocked.value = false } })

async function send() {
    busy.value = true
    msg.value = ''
    try {
        await profilesApi.report(props.username, { reasons: reasons.value, comment: comment.value.trim(), appVersion: VERSION_LABEL })
        sent.value = true
        msg.value = tr('js.ProfileReportModal.graciasRecibimosTuReporte')
    } catch (e) {
        msg.value = e?.message || tr('js.ProfileReportModal.noSePudoEnviarIntenta')
    } finally {
        busy.value = false
    }
}
</script>
