<template>
    <DocPage title="Créditos">
        <template #intro>
            <p>Tlahtolcalli existe gracias a personas que comparten su lengua. Aquí están quienes dieron o revisaron el
                material de cada curso, con su permiso y como eligieron aparecer.</p>
            <p>Los cursos que todavía no tienen hablantes se armaron a partir de investigación y pueden tener errores.
                ¿Hablas alguna de estas lenguas? <a class="lnk" :href="mail('[Proponer] Quiero colaborar')">Escríbenos</a>.</p>
        </template>

        <p v-if="state === 'loading'" class="mt-10 text-gray-400" role="status">Cargando créditos…</p>
        <p v-else-if="state === 'error'" class="mt-10 text-gray-400" role="status">
            No pudimos cargar los créditos. <button type="button" class="lnk underline" @click="load">Intenta de nuevo</button>.
        </p>

        <ul v-else class="mt-10 space-y-5">
            <li v-for="l in languages" :key="l.code" class="rounded-xl border border-line bg-surface-2 p-5 md:p-6">
                <div class="flex items-center gap-3 mb-3">
                    <span class="text-2xl" aria-hidden="true">{{ l.flag }}</span>
                    <div class="min-w-0">
                        <h2 class="!m-0 text-xl font-bold">{{ l.name }}</h2>
                        <p v-if="l.nativeName" class="!m-0 text-sm text-gray-400">{{ l.nativeName }}</p>
                    </div>
                    <span v-if="l.draft" class="ml-auto shrink-0 text-[11px] font-bold uppercase tracking-wider px-2 py-0.5 rounded bg-cempasuchil/15 text-cempasuchil">
                        En pruebas
                    </span>
                </div>

                <ul v-if="l.credits.length" class="space-y-3">
                    <li v-for="c in l.credits" :key="c.name" class="flex gap-3 items-start">
                        <UserAvatar :name="c.name" :size="40" class="shrink-0" />
                        <div class="min-w-0">
                            <p class="!m-0 font-semibold text-gray-100">
                                <router-link v-if="c.username" :to="`/app/u/${c.username}`" class="hover:underline">{{ c.name }}</router-link>
                                <template v-else>{{ c.name }}</template>
                                <span v-if="c.variant" class="font-normal text-gray-400"> · {{ c.variant }}</span>
                            </p>
                            <p class="!m-0 text-sm">{{ c.role }}</p>
                            <p v-if="safeLinks(c).length" class="!m-0 mt-1 flex flex-wrap gap-x-4 gap-y-1 text-sm">
                                <a v-for="ln in safeLinks(c)" :key="ln.url" :href="ln.url" target="_blank" rel="noopener"
                                    class="lnk" :aria-label="`${ln.label} de ${c.name} (se abre en otra pestaña)`">{{ ln.label }} ↗</a>
                            </p>
                        </div>
                    </li>
                </ul>
                <p v-else class="!m-0 text-sm text-gray-400">
                    Armado a partir de investigación, todavía sin revisión de hablantes.
                </p>

                <!-- Invitación a colaborar en cada curso (tenga o no créditos) -->
                <p class="!mt-3 !mb-0 text-sm">
                    <a class="lnk font-semibold" :href="mail(`[Proponer] Colaborar en ${l.name}`)">
                        ¿Hablas {{ l.name.toLowerCase() }}? ¡Ayúdanos a extender y corregir el curso!
                    </a>
                </p>
            </li>
        </ul>
    </DocPage>
</template>

<script setup>
// Créditos de los cursos (ct_credits, solo quien aceptó aparecer). Los cursos en pruebas solo salen en el
// front de desarrollo para tester/admin, igual que en el selector de idiomas.
import { onMounted, ref } from 'vue'
import DocPage from '../../components/public/DocPage.vue'
import UserAvatar from '../../components/ui/UserAvatar.vue'
import { creditsApi } from '../../api/apiClient.js'

const MAIL = 'contacto.tlahtolcalli@gmail.com'
const mail = (subject) => `mailto:${MAIL}?subject=${encodeURIComponent(subject)}`
// Redes de la persona; solo enlaces https
const safeLinks = (c) => (Array.isArray(c.links) ? c.links : []).filter((l) => /^https:\/\//.test(l?.url || ''))

const languages = ref([])
const state = ref('loading')

async function load() {
    state.value = 'loading'
    try {
        const list = await creditsApi.all()
        // Primero los cursos con hablantes
        languages.value = (Array.isArray(list) ? list : [])
            .map((l) => ({ ...l, credits: Array.isArray(l.credits) ? l.credits : [] }))
            .sort((a, b) => (b.credits.length > 0) - (a.credits.length > 0))
        state.value = 'ok'
    } catch {
        state.value = 'error'
    }
}

onMounted(load)
</script>
