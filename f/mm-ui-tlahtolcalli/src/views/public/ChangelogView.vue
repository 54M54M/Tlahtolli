<template>
    <DocPage :title="$t('ChangelogView.novedades')">
        <template #intro>
            <p>{{ $t('ChangelogView.loQueCambiaEnTlahtolcalli') }} <a class="lnk" :href="`mailto:${MAIL}?subject=%5BProponer%5D%20Sugerencia`">{{ MAIL }}</a>.</p>
            <p>{{ $t('ChangelogView.tambienPublicamosLosAvancesEn') }}
                <a class="lnk" href="https://x.com/tlahtolcalli" target="_blank" rel="noopener me">{{ $t('ChangelogView.tlahtolcalli') }}</a>.</p>
        </template>

        <p v-if="someUntranslated" class="mt-6 rounded-lg bg-gray-800 px-3 py-2 text-sm text-gray-300">{{ $t('lang.notasEspanol') }}</p>

        <ol class="mt-10 relative border-l border-line ml-2">
            <li v-for="(r, i) in CHANGELOG" :key="r.date + (r.version || '')" class="pl-6 pb-10 last:pb-0 relative">
                <span class="absolute -left-[7px] top-2 w-3 h-3 rounded-full"
                    :class="i === 0 ? 'bg-turquesa ring-4 ring-turquesa/20' : 'bg-line'"></span>
                <div class="flex flex-wrap items-baseline gap-x-3 gap-y-1 mb-1">
                    <h2 class="!m-0 text-xl md:text-2xl font-bold">{{ changelogText(r.title) }}</h2>
                    <span v-if="r.version" class="text-xs font-semibold px-2 py-0.5 rounded-full bg-surface-2 border border-line text-gray-300 tabular-nums">v{{ r.version }}</span>
                </div>
                <p class="!mt-0 text-sm text-gray-400 mb-4"><time :datetime="r.date">{{ formatChangelogDate(r.date) }}</time></p>
                <ul class="space-y-2">
                    <li v-for="(it, j) in r.items" :key="j" class="flex gap-3 items-start">
                        <span class="shrink-0 mt-0.5 text-[11px] font-bold uppercase tracking-wider px-2 py-0.5 rounded"
                            :class="TYPES[it.type].cls">{{ TYPES[it.type].label }}</span>
                        <span>{{ changelogText(it.text) }}</span>
                    </li>
                </ul>
            </li>
        </ol>
    </DocPage>
</template>

<script setup>
import DocPage from '../../components/public/DocPage.vue'
import SupportCard from '../../components/app/SupportCard.vue'
import { CHANGELOG, formatChangelogDate, changelogText, isTranslated } from '../../data/app/changelog'
import { t as tr } from '../../i18n/index.js'

const MAIL = 'contacto.tlahtolcalli@gmail.com'
// Las versiones anteriores a la 4.17.0 están solo en español
const someUntranslated = CHANGELOG.some((r) => !isTranslated(r))
const TYPES = {
    nuevo: { label: tr('js.ChangelogView.nuevo'), cls: 'bg-turquesa/15 text-turquesa' },
    mejora: { label: tr('js.ChangelogView.mejora'), cls: 'bg-azul-maya/15 text-azul-maya' },
    correccion: { label: tr('js.ChangelogView.correccion'), cls: 'bg-cempasuchil/15 text-cempasuchil' },
}
</script>
