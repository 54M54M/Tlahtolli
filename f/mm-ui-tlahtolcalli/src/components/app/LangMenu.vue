<template>
    <!-- Idioma de la app antes de entrar (Iniciar sesión / Registro): «🌐 ES ▾» con Español, Inglés y Portugués -->
    <div class="relative" ref="root">
        <button type="button" class="h-11 flex items-center gap-1.5 rounded-full border border-line bg-surface-3 px-3 text-sm font-semibold text-gray-100 hover:border-turquesa transition-colors"
            :aria-label="$t('lang.cambiar')" :aria-expanded="open" aria-haspopup="listbox" @click="open = !open">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                <circle cx="12" cy="12" r="9" /><path d="M3 12h18M12 3c2.5 2.7 3.8 5.7 3.8 9s-1.3 6.3-3.8 9c-2.5-2.7-3.8-5.7-3.8-9S9.5 5.7 12 3z" />
            </svg>
            {{ current.toUpperCase() }}
            <span class="text-gray-500 text-xs" aria-hidden="true">▾</span>
        </button>
        <ul v-if="open" role="listbox" :aria-label="$t('lang.cambiar')"
            class="absolute right-0 top-full mt-2 w-44 rounded-xl bg-surface-1 border border-line shadow-2xl p-1.5 z-20">
            <li v-for="l in LANGS" :key="l" role="option" :aria-selected="l === current">
                <button type="button" class="w-full flex items-center justify-between rounded-lg px-3 py-2 text-left hover:bg-gray-700/60"
                    :class="l === current ? 'bg-turquesa/15' : ''" @click="choose(l)">
                    <span><b class="block">{{ $t('lang.' + l) }}</b><span class="block text-[11px] text-gray-400">{{ l.toUpperCase() }}</span></span>
                    <span v-if="l === current" class="text-turquesa" aria-hidden="true">✓</span>
                </button>
            </li>
        </ul>
    </div>
</template>

<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { LANGS, lang, setLang } from '../../i18n/index.js'
import { tellServiceWorker } from '../../i18n/accountLang.js'

const current = lang()
const open = ref(false)
const root = ref(null)

function choose(l) {
    open.value = false
    if (l === current) return
    tellServiceWorker(l)
    setLang(l)   // recarga; al iniciar sesión o crear la cuenta se guarda en ella
}

function outside(e) { if (root.value && !root.value.contains(e.target)) open.value = false }
onMounted(() => document.addEventListener('pointerdown', outside))
onBeforeUnmount(() => document.removeEventListener('pointerdown', outside))
</script>
