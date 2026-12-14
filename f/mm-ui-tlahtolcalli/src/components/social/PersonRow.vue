<template>
    <!-- Fila de persona (búsqueda y sugerencias): avatar, usuario, por qué sale y botón Seguir -->
    <li class="flex items-center gap-3 py-2.5">
        <router-link :to="`/app/u/${person.username}`" class="flex items-center gap-3 min-w-0 flex-1">
            <UserAvatar :name="person.username" :size="40" />
            <span class="min-w-0">
                <span class="block truncate font-semibold">@{{ person.username }}</span>
                <span class="block text-xs text-gray-400 truncate">
                    <span v-if="person.flag" class="mr-1" aria-hidden="true">{{ person.flag }}</span>{{ reason }}
                </span>
            </span>
        </router-link>
        <FollowButton v-if="person.relation !== 'accepted'" compact :username="person.username" :relation="person.relation"
            :follows-me="person.followsMe" :is-public="person.isPublic !== false" @change="(v) => (person.relation = v)" />
        <span v-else class="text-xs text-gray-400 px-2">{{ $t('PersonRow.siguiendo') }}</span>
    </li>
</template>

<script setup>
import { computed } from 'vue'
import UserAvatar from '../ui/UserAvatar.vue'
import FollowButton from './FollowButton.vue'
import { t as tr } from '../../i18n/index.js'

const props = defineProps({
    /** { username, level, flag, relation, followsMe, isPublic, mutual? } */
    person: { type: Object, required: true },
    /** En sugerencias se explica por qué sale; en la búsqueda, el nivel */
    suggestion: { type: Boolean, default: false },
})

const reason = computed(() => {
    const p = props.person
    if (p.followsMe) return tr('js.PersonRow.teSigue')
    if (props.suggestion && p.mutual > 0) return p.mutual === 1 ? tr('js.PersonRow.loSigue1DeTus') : tr('js.PersonRow.loSiguen0DeTus', [p.mutual])
    if (props.suggestion) return tr('js.PersonRow.estudiaTuMismoIdioma')
    return `Nivel ${p.level}`
})
</script>
