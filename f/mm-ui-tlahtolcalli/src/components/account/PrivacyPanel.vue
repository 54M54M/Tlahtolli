<template>
    <div class="space-y-4">
        <!-- Perfil público (cualquiera con sesión lo ve y lo sigue) o privado (seguir pide permiso) -->
        <Card class="bg-gray-800 rounded-lg p-4 space-y-2">
            <p v-if="profilePublic === null" class="text-sm text-gray-400">Cargando…</p>
            <Toggle v-else id="pref-public" label="Perfil público" :model-value="profilePublic" confirm
                :disabled="publicBusy" @change="togglePublic"
                :hint="profilePublic
                    ? 'Cualquier persona con cuenta puede ver tu progreso y seguirte.'
                    : 'Solo tus seguidores aprobados ven tu progreso; quien quiera seguirte te envía una solicitud.'" />
            <p v-if="publicMsg" class="text-xs text-turquesa" role="status">{{ publicMsg }}</p>
        </Card>

        <!-- Usuarios bloqueados: no ven tu perfil ni te siguen, y no aparecen en tus listas -->
        <Card class="bg-gray-800 rounded-lg p-4">
            <h3 class="font-bold mb-1">Usuarios bloqueados</h3>
            <p v-if="!blocked.length" class="text-sm text-gray-400">No has bloqueado a nadie.</p>
            <ul v-else class="divide-y divide-gray-700">
                <li v-for="b in blocked" :key="b.username" class="flex items-center justify-between gap-3 py-2">
                    <span class="text-sm truncate">@{{ b.username }}</span>
                    <button type="button" :disabled="unblocking === b.username"
                        class="text-xs px-3 py-1.5 rounded-lg bg-gray-700 hover:bg-gray-600 font-semibold disabled:opacity-50"
                        @click="unblock(b.username)">Desbloquear</button>
                </li>
            </ul>
        </Card>

        <!-- Tus datos: descarga y eliminación viven en Perfil (EditProfileView) -->
        <router-link to="/app/perfil/editar"
            class="tl-raise flex items-center justify-between gap-3 bg-gray-800 hover:bg-gray-700 rounded-lg p-4">
            <span>
                <span class="block font-bold">Tus datos</span>
                <span class="block text-sm text-gray-400">Descargar mis datos o eliminar la cuenta</span>
            </span>
            <ChevronRight class="w-5 h-5 text-gray-400 shrink-0" aria-hidden="true" />
        </router-link>
    </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { ChevronRight } from 'lucide-vue-next'
import Card from '../ui/Card.vue'
import Toggle from '../ui/Toggle.vue'
import { profilesApi } from '../../api/apiClient.js'

// Perfil público/privado (GET /profiles/me); null mientras carga o sin conexión
const profilePublic = ref(null)
const publicBusy = ref(false)
const publicMsg = ref('')
const blocked = ref([])
const unblocking = ref('')

onMounted(async () => {
    try { profilePublic.value = (await profilesApi.me())?.isPublic !== false } catch { /* sin conexión */ }
    try { blocked.value = (await profilesApi.blocks()) || [] } catch { /* sin conexión */ }
})

async function unblock(username) {
    unblocking.value = username
    try {
        await profilesApi.unblock(username)
        blocked.value = blocked.value.filter((b) => b.username !== username)
    } catch { /* se queda como estaba */ } finally {
        unblocking.value = ''
    }
}

async function togglePublic(value) {
    publicBusy.value = true
    publicMsg.value = ''
    try {
        const r = await profilesApi.setPublic(value)
        profilePublic.value = r?.profilePublic ?? value
        publicMsg.value = profilePublic.value
            ? 'Tu perfil es público. Las solicitudes pendientes se aceptaron.'
            : 'Tu perfil es privado. Quien ya te sigue lo sigue viendo.'
    } catch { /* se queda como estaba */ } finally {
        publicBusy.value = false
    }
}
</script>
