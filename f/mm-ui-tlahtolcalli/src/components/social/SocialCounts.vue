<template>
    <!-- Cursos · Siguiendo · Seguidores (al tocar un número abre esa lista) -->
    <dl class="grid grid-cols-3 gap-2 text-left">
        <component :is="coursesLink ? 'router-link' : 'div'" :to="coursesLink || undefined"
            :class="coursesLink ? 'text-left rounded hover:bg-white/5 -m-1 p-1' : ''"
            :aria-label="coursesLink ? $t('SocialCounts.misCursos') : undefined">
            <dd class="flex items-center gap-1 text-lg font-bold min-h-[1.75rem]">
                <template v-if="courses?.length">
                    <span v-for="c in courses.slice(0, 2)" :key="c.code" :title="c.name" aria-hidden="true">{{ c.flag }}</span>
                    <span v-if="courses.length > 2" class="text-xs font-bold border border-gray-600 rounded px-1.5 py-0.5 text-gray-300">+{{ courses.length - 2 }}</span>
                </template>
                <span v-else class="text-gray-500">—</span>
            </dd>
            <dt class="text-xs text-gray-400">{{ courses?.length === 1 ? $t('SocialCounts.curso') : $t('SocialCounts.cursos') }}</dt>
        </component>
        <button type="button" class="text-left rounded hover:bg-white/5 -m-1 p-1" @click="$emit('open', 'following')">
            <dd class="text-lg font-bold">{{ following ?? 0 }}</dd>
            <dt class="text-xs text-gray-400">{{ $t('SocialCounts.siguiendo') }}</dt>
        </button>
        <button type="button" class="text-left rounded hover:bg-white/5 -m-1 p-1" @click="$emit('open', 'followers')">
            <dd class="text-lg font-bold">{{ followers ?? 0 }}</dd>
            <dt class="text-xs text-gray-400">{{ followers === 1 ? $t('SocialCounts.seguidor') : $t('SocialCounts.seguidores') }}</dt>
        </button>
    </dl>
</template>

<script setup>
defineProps({
    courses: { type: Array, default: () => [] },
    following: { type: Number, default: 0 },
    followers: { type: Number, default: 0 },
    /** En mi perfil: tocar «Cursos» abre Mis cursos */
    coursesLink: { type: String, default: '' },
})
defineEmits(['open'])
</script>
