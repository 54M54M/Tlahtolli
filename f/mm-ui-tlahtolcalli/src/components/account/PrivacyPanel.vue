<template>
    <div class="space-y-4">
        <!-- Perfil público (cualquiera con sesión lo ve y lo sigue) o privado (seguir pide permiso) -->
        <Card class="bg-gray-800 rounded-lg p-4 space-y-2">
            <p v-if="profilePublic === null" class="text-sm text-gray-400">{{ $t('PrivacyPanel.cargando') }}</p>
            <Toggle v-else id="pref-public" :label="$t('PrivacyPanel.perfilPublico')" :model-value="profilePublic" confirm
                :disabled="publicBusy" @change="togglePublic"
                :hint="profilePublic
                    ? $t('PrivacyPanel.cualquierPersonaConCuentaPuede')
                    : $t('PrivacyPanel.soloTusSeguidoresAprobadosVen')" />
            <p v-if="publicMsg" class="text-xs text-turquesa" role="status">{{ publicMsg }}</p>
        </Card>

        <!-- Usuarios bloqueados: no ven tu perfil ni te siguen, y no aparecen en tus listas -->
        <Card class="bg-gray-800 rounded-lg p-4">
            <h3 class="font-bold mb-1">{{ $t('PrivacyPanel.usuariosBloqueados') }}</h3>
            <p v-if="!blocked.length" class="text-sm text-gray-400">{{ $t('PrivacyPanel.noHasBloqueadoANadie') }}</p>
            <ul v-else class="divide-y divide-gray-700">
                <li v-for="b in blocked" :key="b.username" class="flex items-center justify-between gap-3 py-2">
                    <span class="text-sm truncate">@{{ b.username }}</span>
                    <button type="button" :disabled="unblocking === b.username"
                        class="text-xs px-3 py-1.5 rounded-lg bg-gray-700 hover:bg-gray-600 font-semibold disabled:opacity-50"
                        @click="unblock(b.username)">{{ $t('PrivacyPanel.desbloquear') }}</button>
                </li>
            </ul>
        </Card>

        <!-- Tus datos: descarga y eliminación viven en Perfil (EditProfileView) -->
        <router-link to="/app/perfil/editar"
            class="tl-raise flex items-center justify-between gap-3 bg-gray-800 hover:bg-gray-700 rounded-lg p-4">
            <span>
                <span class="block font-bold">{{ $t('PrivacyPanel.tusDatos') }}</span>
                <span class="block text-sm text-gray-400">{{ $t('PrivacyPanel.descargarMisDatosOEliminar') }}</span>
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
import { t as tr } from '../../i18n/index.js'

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
            ? tr('js.PrivacyPanel.tuPerfilEsPublicoLas')
            : tr('js.PrivacyPanel.tuPerfilEsPrivadoQuien')
    } catch { /* se queda como estaba */ } finally {
        publicBusy.value = false
    }
}
</script>
