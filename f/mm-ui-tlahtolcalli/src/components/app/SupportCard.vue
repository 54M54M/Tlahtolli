<template>
    <!-- «Apoya el proyecto» (Ko-fi): Ajustes, portada y Novedades públicas. El enlace vive en src/data/app/support.js. -->
    <section v-if="show" class="rounded-lg bg-gradient-to-br from-barro/25 to-gray-800 border border-barro/40 p-4 text-white">
        <p class="font-bold text-lg mb-1">{{ $t('SupportCard.tlahtolcalliEsGratisYSeguira') }}</p>
        <p class="text-sm text-gray-300 mb-3">
            {{ $t('SupportCard.siQuieresAyudarTuAportacion') }}
        </p>
        <a :href="url" target="_blank" rel="noopener"
            class="w-full flex items-center justify-center gap-2 bg-[#e0607e] hover:brightness-110 text-white font-bold py-3 rounded-lg no-underline">
            <svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true">
                <path d="M4 7h13v6a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5V7z" fill="#fff" />
                <path d="M17 8h1.5a2.5 2.5 0 0 1 0 5H17" fill="none" stroke="#fff" stroke-width="2" />
                <path d="M10.5 15s-3-1.8-3-3.6a1.5 1.5 0 0 1 3-.4 1.5 1.5 0 0 1 3 .4c0 1.8-3 3.6-3 3.6z" fill="#e0607e" />
            </svg>
            {{ $t('SupportCard.apoyarEnKoFi') }}
        </a>
        <p class="text-[11px] text-gray-400 mt-2 text-center">{{ $t('SupportCard.noDaTominNiVentajas') }}</p>
    </section>
</template>

<script setup>
import { KOFI_URL, hasSupport } from '../../data/app/support.js'

const url = KOFI_URL
const show = hasSupport()
</script>
