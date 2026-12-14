<template>
    <!-- Con marco: el avatar se achica al círculo central y el marco (SVG) va encima (src/data/account/frameArt.js) -->
    <span v-if="art" class="relative inline-block shrink-0 select-none" :style="box">
        <img :src="src" :alt="alt" draggable="false" class="absolute rounded-full"
            :style="{ width: '64%', height: '64%', left: '18%', top: '18%' }" />
        <svg viewBox="0 0 100 100" class="absolute inset-0 w-full h-full pointer-events-none overflow-visible" aria-hidden="true" v-html="art"></svg>
    </span>
    <img v-else :src="src" :alt="alt" :width="size" :height="size" draggable="false"
        class="shrink-0 rounded-full select-none" :style="box" />
</template>

<script setup>
// Avatar del usuario generado con Blobatar (https://blobatar.dev).
// Es determinista: el mismo nombre de usuario siempre da el mismo avatar, así
// que no se guarda ninguna imagen ni se llama a ningún servidor.
// El marco del perfil se pide solo (src/data/account/frames.js) salvo que se pase :frame o plain.
import { computed } from 'vue'
import { blobatarUri } from 'blobatar/uri'
import { t as tr } from '../../i18n/index.js'
import { frameArt, frameUid } from '../../data/account/frameArt.js'
import { frameOf } from '../../data/account/frames.js'

/** Semilla del avatar por defecto, mientras todavía no hay usuario (registro vacío). */
const DEFAULT_SEED = 'tlahtolcalli'

const props = defineProps({
    /** Nombre de usuario del que sale el avatar. */
    name: { type: String, default: '' },
    /** Tamaño en px. */
    size: { type: Number, default: 40 },
    /**
     * Fondo detrás del avatar: 'circle', 'squircle' o 'square'.
     * Por defecto es transparente. Acepta false, 'false' o 'none' como transparente
     * (background="false" sin dos puntos llega como texto, no como booleano).
     */
    background: { type: [String, Boolean], default: false },
    /** Marco a mostrar (vista previa al elegir). Sin pasarlo, se usa el marco que eligió el usuario. */
    frame: { type: String, default: undefined },
    /** Sin marco (avatares de ejemplo o de créditos). */
    plain: { type: Boolean, default: false },
})

const name = computed(() => (props.name || '').trim())
const seed = computed(() => name.value || DEFAULT_SEED)

const backdrop = computed(() =>
    ['circle', 'squircle', 'square'].includes(props.background) ? props.background : false)

const src = computed(() => blobatarUri(seed.value, { background: backdrop.value }))

const alt = computed(() => (name.value ? tr('js.UserAvatar.avatarDe0', [name.value]) : 'Avatar'))

const frameId = computed(() => {
    if (props.plain) return null
    if (props.frame !== undefined) return props.frame
    return name.value ? frameOf(name.value)?.frame ?? null : null
})

const uid = frameUid()      // id propios para los degradados del marco
const art = computed(() => frameArt(frameId.value, uid))

const box = computed(() => ({ width: `${props.size}px`, height: `${props.size}px` }))
</script>
