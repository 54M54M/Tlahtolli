<template>
    <!-- Seguir · Siguiendo · Solicitado. Perfil privado: seguir deja una solicitud hasta que la acepte. -->
    <button type="button" :disabled="busy" @click="toggle"
        class="inline-flex items-center justify-center gap-2 rounded-lg font-bold transition-colors disabled:opacity-60"
        :class="[compact ? 'px-3 py-1.5 text-xs' : 'w-full py-3 text-sm uppercase tracking-wide', style]"
        :aria-pressed="relation !== 'none'" :aria-label="aria">
        <component :is="icon" :class="compact ? 'w-4 h-4' : 'w-5 h-5'" aria-hidden="true" />
        <span>{{ label }}</span>
    </button>
    <ConfirmDialog :open="asking" :title="`¿Dejar de seguir a @${username}?`"
        :message="isPublic ? 'Dejarás de ver su progreso en tu lista de Siguiendo.' : 'Su perfil es privado: para volver a seguirlo tendrá que aceptar tu solicitud.'"
        confirm-text="Dejar de seguir" danger @confirm="asking = false; run()" @cancel="asking = false" />
</template>

<script setup>
import { computed, ref } from 'vue'
import { UserPlus, UserCheck, Clock } from 'lucide-vue-next'
import { profilesApi } from '../../api/apiClient.js'
import ConfirmDialog from '../ConfirmDialog.vue'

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

const label = computed(() => {
    if (props.relation === 'accepted') return 'Siguiendo'
    if (props.relation === 'pending') return 'Solicitado'
    if (!props.isPublic) return 'Solicitar seguir'
    return props.followsMe ? 'Seguir también' : 'Seguir'
})
const icon = computed(() => (props.relation === 'accepted' ? UserCheck : props.relation === 'pending' ? Clock : UserPlus))
const style = computed(() => (props.relation === 'none'
    ? 'bg-turquesa-deep hover:bg-turquesa-deeper text-white'
    : 'border border-gray-600 text-gray-200 hover:border-error hover:text-error'))
const aria = computed(() => (props.relation === 'accepted' ? `Dejar de seguir a ${props.username}`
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
