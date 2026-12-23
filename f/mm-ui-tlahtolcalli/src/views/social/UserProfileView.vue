<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="profile ? profile.username : $t('UserProfileView.perfil')" show-back history-back back-route="/app/perfil" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-20 md:pb-8 w-full md:max-w-xl mx-auto space-y-4">
            <p v-if="state === 'loading'" class="text-center text-gray-400 py-16" role="status">{{ $t('UserProfileView.cargandoPerfil') }}</p>

            <div v-else-if="state === 'missing'" class="text-center py-16">
                <p class="text-lg font-bold">{{ $t('UserProfileView.noEncontramosA0', [route.params.username]) }}</p>
                <router-link to="/app" class="text-turquesa text-sm hover:underline">{{ $t('UserProfileView.volverAlInicio') }}</router-link>
            </div>
            <p v-else-if="state === 'error'" class="text-center text-gray-400 py-16">{{ $t('UserProfileView.noSePudoCargarEl') }}</p>

            <!-- Bloqueado por mí -->
            <section v-else-if="profile?.blockedByMe" class="bg-gray-800 rounded-lg p-6 text-center">
                <Ban class="w-8 h-8 mx-auto text-gray-500 mb-2" aria-hidden="true" />
                <p class="font-bold">{{ $t('UserProfileView.bloqueasteA0', [profile.username]) }}</p>
                <p class="text-sm text-gray-400 mt-1">{{ $t('UserProfileView.noPuedeVerTuPerfil') }}</p>
                <button type="button" :disabled="busy" class="mt-4 px-5 py-2.5 rounded-lg bg-gray-700 hover:bg-gray-600 font-semibold disabled:opacity-50"
                    @click="unblock">{{ $t('UserProfileView.desbloquear') }}</button>
            </section>

            <template v-else-if="profile">
                <!-- Encabezado -->
                <section class="bg-gray-800 rounded-lg overflow-hidden">
                    <div class="relative flex justify-center py-6 bg-gradient-to-b from-turquesa-deep/40 to-transparent">
                        <UserAvatar :name="profile.username" :size="128" />
                        <div class="absolute top-2 right-2">
                            <button type="button" class="p-2 rounded-full hover:bg-black/30" :aria-label="$t('UserProfileView.masOpciones')"
                                :aria-expanded="menu" aria-haspopup="menu" @click="menu = !menu">
                                <MoreHorizontal class="w-5 h-5" aria-hidden="true" />
                            </button>
                            <div v-if="menu" class="fixed inset-0 z-10" aria-hidden="true" @click="menu = false"></div>
                            <ul v-if="menu" role="menu" class="absolute right-0 mt-1 z-20 w-44 bg-gray-900 border border-gray-700 rounded-lg py-1 shadow-lg">
                                <li role="none"><button role="menuitem" type="button" class="w-full flex items-center gap-2 px-3 py-2.5 text-sm hover:bg-gray-800"
                                    @click="menu = false; reporting = true"><Flag class="w-4 h-4" aria-hidden="true" />{{ $t('UserProfileView.reportar') }}</button></li>
                                <li role="none"><button role="menuitem" type="button" class="w-full flex items-center gap-2 px-3 py-2.5 text-sm text-error hover:bg-gray-800"
                                    @click="menu = false; confirmBlock = true"><Ban class="w-4 h-4" aria-hidden="true" />{{ $t('UserProfileView.bloquear') }}</button></li>
                            </ul>
                        </div>
                    </div>
                    <div class="px-4 pb-4 space-y-4">
                        <p class="text-xs font-bold uppercase tracking-wider text-gray-400">
                            {{ $t('UserProfileView.n0SeUnioEn1', [profile.username, joinYear]) }}
                            <span v-if="!profile.isPublic" class="ml-1 inline-flex items-center gap-1 normal-case tracking-normal">
                                <Lock class="w-3 h-3" aria-hidden="true" />{{ $t('UserProfileView.privado') }}
                            </span>
                        </p>
                        <PlanBadge :plan="frameOf(profile.username)?.plan" :badges="frameOf(profile.username)?.badges" />
                        <CollaboratorBadge :items="profile.collaborator" />
                        <SocialCounts :courses="profile.courses" :following="profile.following" :followers="profile.followers"
                            @open="openList" />
                        <FollowButton :username="profile.username" :relation="profile.relation" :follows-me="profile.followsMe"
                            :is-public="profile.isPublic" @change="onFollow" />
                        <p v-if="profile.followsMe && profile.relation === 'none'" class="text-xs text-gray-400 text-center -mt-2">{{ $t('UserProfileView.teSigue') }}</p>
                    </div>
                </section>

                <!-- Perfil privado -->
                <section v-if="!profile.canView" class="bg-gray-800 rounded-lg p-6 text-center">
                    <Lock class="w-8 h-8 mx-auto text-gray-500 mb-2" aria-hidden="true" />
                    <p class="font-bold">{{ $t('UserProfileView.estePerfilEsPrivado') }}</p>
                    <p class="text-sm text-gray-400 mt-1">
                        {{ profile.relation === 'pending'
                            ? $t('UserProfileView.tuSolicitudEstaEnviadaVeras')
                            : $t('UserProfileView.sigueloParaVerSuProgreso') }}
                    </p>
                </section>

                <template v-else>
                    <!-- Resumen -->
                    <section class="bg-gray-800 rounded-lg p-4">
                        <h3 class="text-xs font-bold uppercase tracking-wider text-gray-400 mb-3">{{ $t('UserProfileView.resumen') }}</h3>
                        <dl class="grid grid-cols-2 gap-3">
                            <div class="flex items-center gap-2">
                                <StreakFlame :days="profile.streak || 0" size="1.6em" />
                                <div><dd class="font-bold">{{ profile.streak || 0 }} {{ profile.streak === 1 ? $t('UserProfileView.dia') : $t('UserProfileView.dias') }}</dd><dt class="text-xs text-gray-400">{{ $t('UserProfileView.racha') }}</dt></div>
                            </div>
                            <div class="flex items-center gap-2">
                                <Zap class="w-6 h-6 text-cempasuchil" aria-hidden="true" />
                                <div><dd class="font-bold">{{ (profile.totalXp || 0).toLocaleString(dateLocale()) }} XP</dd><dt class="text-xs text-gray-400">{{ $t('UserProfileView.total') }}</dt></div>
                            </div>
                            <div class="flex items-center gap-2">
                                <span class="w-6 h-6 rounded-full bg-turquesa-deep text-xs font-bold flex items-center justify-center" aria-hidden="true">{{ profile.level }}</span>
                                <div><dd class="font-bold">{{ $t('UserProfileView.nivel0', [profile.level]) }}</dd><dt class="text-xs text-gray-400">{{ $t('UserProfileView.nivel') }}</dt></div>
                            </div>
                            <div class="flex items-center gap-2">
                                <Trophy class="w-6 h-6 text-cempasuchil" aria-hidden="true" />
                                <div><dd class="font-bold">{{ profile.achievements || 0 }}</dd><dt class="text-xs text-gray-400">{{ profile.achievements === 1 ? $t('UserProfileView.logro') : $t('UserProfileView.logros') }}</dt></div>
                            </div>
                        </dl>
                    </section>

                    <FriendsCard ref="friends" :key="`${profile.username}-${listKey}`" :username="profile.username" :initial="listTab" />
                </template>
            </template>
        </main>

        <ProfileReportModal v-if="profile" :open="reporting" :username="profile.username" @close="reporting = false" @blocked="blockedFromReport = true" />
        <ConfirmDialog :open="confirmBlock" :title="$t('UserProfileView.bloquearA0', [profile?.username])"
            :message="$t('UserProfileView.dejaranDeSeguirseMutuamenteNo')"
            :confirm-text="$t('UserProfileView.bloquear')" :cancel-text="$t('UserProfileView.cancelar')" danger
            @confirm="block" @cancel="confirmBlock = false">
            <template #icon>
                <img :src="tochTriste" alt="" class="mx-auto w-24 mb-3 select-none" draggable="false">
            </template>
        </ConfirmDialog>
    </div>
</template>

<script setup>
// Perfil de otro usuario (/app/u/:username). Nunca muestra nombre completo ni correo.
import { computed, nextTick, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Ban, Flag, Lock, MoreHorizontal, Trophy, Zap } from 'lucide-vue-next'
import Header from '../../components/layout/vHeader.vue'
import { dateLocale } from '../../i18n/index.js'
import UserAvatar from '../../components/ui/UserAvatar.vue'
import StreakFlame from '../../components/streak/StreakFlame.vue'
import FollowButton from '../../components/social/FollowButton.vue'
import SocialCounts from '../../components/social/SocialCounts.vue'
import CollaboratorBadge from '../../components/social/CollaboratorBadge.vue'
import FriendsCard from '../../components/social/FriendsCard.vue'
import ProfileReportModal from '../../components/social/ProfileReportModal.vue'
import ConfirmDialog from '../../components/ui/ConfirmDialog.vue'
import { toch, TOCH_TRISTE } from '../../data/app/toch.js'
import { profilesApi } from '../../api/apiClient.js'
import PlanBadge from '../../components/ui/PlanBadge.vue'
import { frameOf } from '../../data/account/frames.js'

const route = useRoute()
const router = useRouter()
const profile = ref(null)
const state = ref('loading')
const listTab = ref('following')
const listKey = ref(0)
const friends = ref(null)
const menu = ref(false)
const reporting = ref(false)
// Bloqueado desde el reporte: al cerrar el modal se muestra «Bloqueaste a @x»
const blockedFromReport = ref(false)
watch(reporting, (open) => { if (!open && blockedFromReport.value) { blockedFromReport.value = false; load() } })
const confirmBlock = ref(false)
const tochTriste = toch(TOCH_TRISTE)
const busy = ref(false)

const joinYear = computed(() => (profile.value?.joinDate ? String(profile.value.joinDate).slice(0, 4) : '—'))

async function load() {
    state.value = 'loading'
    try {
        const p = await profilesApi.get(route.params.username)
        if (p?.isMe) { router.replace('/app/perfil'); return }
        profile.value = p
        state.value = 'ok'
    } catch (e) {
        state.value = e?.status === 404 ? 'missing' : 'error'
    }
}

async function block() {
    confirmBlock.value = false
    busy.value = true
    try { await profilesApi.block(profile.value.username); await load() } catch { /* el estado no cambia */ } finally { busy.value = false }
}

async function unblock() {
    busy.value = true
    try { await profilesApi.unblock(profile.value.username); await load() } catch { /* el estado no cambia */ } finally { busy.value = false }
}

async function onFollow(relation) {
    // Al seguir o dejar de seguir cambian los contadores y, si es privado, lo que se puede ver
    const was = profile.value.relation
    profile.value.relation = relation
    if (was !== relation) await load()
    listKey.value++
}

async function openList(tab) {
    listTab.value = tab
    if (!profile.value?.canView) return
    await nextTick()
    friends.value?.open?.(tab)
    friends.value?.$el?.scrollIntoView?.({ behavior: 'smooth', block: 'start' })
}

watch(() => route.params.username, (n) => { if (n) load() }, { immediate: true })
</script>
