<template>
    <!-- Idioma de la app (Ajustes › Preferencias): se guarda en la cuenta y la app se recarga -->
    <section>
        <h3 class="text-sm text-gray-400 mb-2 px-1">{{ $t('lang.titulo') }}</h3>
        <div class="bg-gray-800 rounded-lg p-1.5 grid grid-cols-2 gap-1.5" role="radiogroup" :aria-label="$t('lang.titulo')">
            <button v-for="l in LANGS" :key="l" type="button" role="radio" :aria-checked="l === current"
                class="rounded-lg border-2 p-3 text-left transition-colors disabled:opacity-60"
                :class="l === current ? 'bg-turquesa/15 border-turquesa' : 'border-transparent hover:bg-gray-700/50'"
                :disabled="busy" @click="choose(l)">
                <span class="block font-bold">{{ $t('lang.' + l) }}</span>
                <span class="block text-xs text-gray-400">{{ $t('lang.desc_' + l) }}</span>
            </button>
        </div>
        <p class="text-[11px] text-gray-500 mt-1.5 px-1">{{ $t('lang.nota') }}</p>
    </section>
</template>

<script setup>
import { ref } from 'vue'
import { LANGS, lang } from '../../i18n/index.js'
import { changeLang } from '../../i18n/accountLang.js'
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()
const current = lang()
const busy = ref(false)

async function choose(l) {
    if (l === current || busy.value) return
    busy.value = true
    await changeLang(l, { signedIn: !!auth.token })
}
</script>
