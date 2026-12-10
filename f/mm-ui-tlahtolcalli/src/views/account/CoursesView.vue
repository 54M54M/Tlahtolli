<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" title="Mis cursos" show-back history-back back-route="/app/perfil" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-20 md:pb-8 w-full md:max-w-md mx-auto space-y-4">
            <p v-if="state === 'loading'" class="py-10 text-center text-sm text-gray-400" role="status">Cargando…</p>
            <section v-else-if="state === 'error'" class="bg-gray-800 rounded-lg p-6 text-center">
                <p class="text-sm text-gray-300">No se pudieron cargar tus cursos.</p>
                <button type="button" class="mt-3 text-sm font-bold text-turquesa hover:underline" @click="load">Reintentar</button>
            </section>

            <template v-else>
                <section class="bg-gray-800 rounded-lg p-4">
                    <ul class="divide-y divide-gray-700/70">
                        <li v-for="c in list" :key="c.id" class="flex items-center gap-3 py-3 first:pt-0 last:pb-0">
                            <span class="w-11 h-11 shrink-0 rounded-full flex items-center justify-center text-xl"
                                :style="{ backgroundColor: c.color || '#2a9d8f' }" aria-hidden="true">{{ c.flag }}</span>
                            <span class="min-w-0 flex-1">
                                <span class="flex items-center gap-2">
                                    <span class="font-bold truncate">{{ c.name }}</span>
                                    <span v-if="c.current" class="shrink-0 text-[10px] font-bold uppercase tracking-wider px-1.5 py-0.5 rounded bg-turquesa-deep">Actual</span>
                                </span>
                                <span class="block text-xs text-gray-400 truncate">
                                    {{ c.nativeName }}<template v-if="c.unitsCompleted"> · {{ c.unitsCompleted }} {{ c.unitsCompleted === 1 ? 'unidad' : 'unidades' }}</template>
                                </span>
                            </span>
                            <template v-if="!c.current">
                                <button type="button" :disabled="busy" class="shrink-0 text-xs font-bold px-3 py-1.5 rounded-lg bg-gray-700 hover:bg-gray-600 disabled:opacity-50"
                                    @click="use(c)">Estudiar</button>
                                <button v-if="list.length > 1" type="button" :disabled="busy"
                                    class="shrink-0 text-xs font-bold px-3 py-1.5 rounded-lg border border-gray-600 hover:border-error hover:text-error disabled:opacity-50"
                                    @click="removing = c">Quitar</button>
                            </template>
                        </li>
                    </ul>
                </section>

                <p class="text-xs text-gray-400 px-1">
                    Tu idioma actual no se puede quitar: para quitarlo, primero empieza a estudiar otro.
                    Al quitar un idioma se borra tu avance en él; tu XP, nivel y logros.
                </p>
                <p v-if="msg" class="text-sm px-1" :class="msgOk ? 'text-turquesa' : 'text-error'" role="status">{{ msg }}</p>
            </template>
        </main>

        <ConfirmDialog :open="!!removing" :title="`¿Quitar ${removing?.name}?`"
            message="Se borrara tu avance en este idioma: unidades, historial y días estudiados, XP, nivel y logros.
            Esto no se puede deshacer. ¡Ten cuidado!"
            confirm-text="Quitar" danger @confirm="remove" @cancel="removing = null" />
    </div>
</template>

<script setup>
// Mis cursos (Perfil → Cursos): idiomas de la cuenta; quitar los que ya no quiere (borra su avance).
// El actual no se puede quitar y siempre queda al menos uno (el back también lo valida).
import { onMounted, ref } from 'vue'
import Header from '../../components/layout/vHeader.vue'
import ConfirmDialog from '../../components/ui/ConfirmDialog.vue'
import { accountApi } from '../../api/apiClient.js'
import { useAuthStore } from '../../stores/auth.js'

const auth = useAuthStore()
const list = ref([])
const state = ref('loading')
const busy = ref(false)
const removing = ref(null)
const msg = ref('')
const msgOk = ref(true)

async function load() {
    state.value = 'loading'
    try {
        list.value = (await accountApi.courses()) || []
        state.value = 'ok'
    } catch {
        state.value = 'error'
    }
}

async function remove() {
    const c = removing.value
    removing.value = null
    if (!c) return
    busy.value = true
    msg.value = ''
    try {
        list.value = (await accountApi.removeCourse(c.id)) || list.value.filter((x) => x.id !== c.id)
        msgOk.value = true
        msg.value = `Quitaste ${c.name}.`
    } catch (e) {
        msgOk.value = false
        msg.value = e?.message || 'No se pudo quitar. Intenta de nuevo.'
    } finally {
        busy.value = false
    }
}

/** Cambiar de idioma desde aquí (así se puede quitar el que era el actual). */
async function use(c) {
    busy.value = true
    msg.value = ''
    try {
        await auth.setLanguage(c.code)
        await load()
        msgOk.value = true
        msg.value = `Ahora estudias ${c.name}.`
    } catch (e) {
        msgOk.value = false
        msg.value = e?.message || 'No se pudo cambiar de idioma.'
    } finally {
        busy.value = false
    }
}

onMounted(load)
</script>
