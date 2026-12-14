<template>
    <!-- Créditos del curso al inicio (Inicio): quién ayudó en esta lengua (ct_credits, solo con su permiso). -->
    <router-link v-if="course" to="/creditos" class="block mb-3 rounded-lg bg-gray-800 hover:bg-gray-700/80 px-3 py-2.5 no-underline text-white"
        data-tl-sound="card">
        <div v-if="people.length" class="flex items-center gap-2">
            <div class="flex -space-x-2 shrink-0" aria-hidden="true">
                <UserAvatar v-for="c in people.slice(0, 3)" :key="c.name" :name="c.name" :size="26" plain class="ring-2 ring-gray-800 rounded-full" />
            </div>
            <p class="text-xs text-gray-300 min-w-0 flex-1">
                {{ $t('CourseCredits.conAyudaDe0', [names]) }}
            </p>
            <span class="text-turquesa text-lg leading-none" aria-hidden="true">›</span>
        </div>
        <p v-else class="text-xs text-gray-300">
            {{ $t('CourseCredits.armadoConInvestigacion0', [course.name?.toLowerCase() || '']) }}
            <span class="text-turquesa font-semibold">{{ $t('CourseCredits.ayudanos') }}</span>
        </p>
    </router-link>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import UserAvatar from '../ui/UserAvatar.vue'
import { creditsApi } from '../../api/apiClient.js'

const props = defineProps({
    /** Código del idioma actual (nhn, hus, zai…) */
    code: { type: String, default: '' },
})

let cache = null
const list = ref([])

async function load() {
    try {
        cache = cache || creditsApi.all()
        const all = await cache
        list.value = Array.isArray(all) ? all : []
    } catch {
        cache = null
        list.value = []
    }
}

onMounted(load)
watch(() => props.code, load)

const course = computed(() => list.value.find((l) => l.code === props.code) || null)
const people = computed(() => (Array.isArray(course.value?.credits) ? course.value.credits : []))
const names = computed(() => {
    const n = people.value.map((c) => c.name)
    return n.length > 3 ? `${n.slice(0, 3).join(', ')}…` : n.join(', ')
})
</script>
