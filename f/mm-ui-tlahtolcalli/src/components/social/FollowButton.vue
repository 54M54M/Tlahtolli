<template>
    <!-- Seguir · Siguiendo · Solicitado. Perfil privado: seguir deja una solicitud hasta que la acepte. -->
    <button type="button" :disabled="busy" @click="toggle"
        class="inline-flex items-center justify-center gap-2 rounded-lg font-bold transition-colors disabled:opacity-60"
        :class="[compact ? 'px-3 py-1.5 text-xs' : 'w-full py-3 text-sm uppercase tracking-wide', style]"
        :aria-pressed="relation !== 'none'" :aria-label="aria">
        <component :is="icon" :class="compact ? 'w-4 h-4' : 'w-5 h-5'" aria-hidden="true" />
        <span>{{ label }}</span>
    </button>
    <ConfirmDialog :open="asking" :title="$t('FollowButton.dejarDeSeguirA0', [username])"
        :message="isPublic ? $t('FollowButton.dejarasDeVerSuProgreso') : $t('FollowButton.suPerfilEsPrivadoPara')"
        :confirm-text="$t('FollowButton.dejarDeSeguir')" danger @confirm="asking = false; run()" @cancel="asking = false">
        <template #icon>
            <img :src="tochTriste" alt="" class="mx-auto w-24 mb-3 select-none" draggable="false">
        </template>
    </ConfirmDialog>
</template>

<script setup>
import { computed, ref } from 'vue'
import { UserPlus, UserCheck, Clock } from 'lucide-vue-next'
import { profilesApi } from '../../api/apiClient.js'
import ConfirmDialog from '../ui/ConfirmDialog.vue'
import { toch, TOCH_TRISTE } from '../../data/app/toch.js'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({
    username: { type: String, required: true },
    /** none · accepted · pending */
    relation: { type: String, default: 'none' },
    /** Me sigue: el botón dice «Seguir también» */
    followsMe: { type: Boolean, default: false },
    isPublic: { type: Boolean, default: true },
    compact: { type: Boolean, default: false },
})
const emit = defineEmits(['change'])
const busy = ref(false)
const asking = ref(false)
const tochTriste = toch(TOCH_TRISTE)

const label = computed(() => {
    if (props.relation === 'accepted') return 'Siguiendo'
    if (props.relation === 'pending') return 'Solicitado'
    if (!props.isPublic) return 'Solicitar'
    return props.followsMe ? tr('js.FollowButton.seguirTambien') : 'Seguir'
})
const icon = computed(() => (props.relation === 'accepted' ? UserCheck : props.relation === 'pending' ? Clock : UserPlus))
const style = computed(() => (props.relation === 'none'
    ? 'bg-turquesa-deep hover:bg-turquesa-deeper text-white'
    : 'border border-gray-600 text-gray-200 hover:border-error hover:text-error'))
const aria = computed(() => (props.relation === 'accepted' ? tr('js.FollowButton.dejarDeSeguirA0', [props.username])
    : props.relation === 'pending' ? `Cancelar solicitud a ${props.username}` : `Seguir a ${props.username}`))

function toggle() {
    if (props.relation === 'accepted') { asking.value = true; return }
    run()
}

async function run() {
    busy.value = true
    try {
        const r = props.relation === 'none'
            ? await profilesApi.follow(props.username)
            : await profilesApi.unfollow(props.username)
        emit('change', r?.relation ?? 'none')
    } catch { /* el api ya avisa */ } finally {
        busy.value = false
    }
}
</script>
