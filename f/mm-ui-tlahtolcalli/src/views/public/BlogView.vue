<template>
    <!-- Blog: entradas sobre cómo se arma cada curso (src/data/app/blog.js) -->
    <PublicShell>
        <main class="px-4 py-12 md:py-16">
            <div class="container mx-auto md:px-16">
                <h1 class="text-4xl md:text-5xl font-bold mb-3">{{ $t('BlogView.blog') }}</h1>
                <p class="text-gray-400 mb-8 max-w-2xl">{{ $t('BlogView.descripcion') }}</p>
                <div class="flex gap-2 mb-8" role="tablist">
                    <button v-for="t in tabs" :key="t.id" type="button" role="tab" :aria-selected="tab === t.id" @click="tab = t.id"
                        class="px-4 py-1.5 rounded-full border text-sm font-semibold transition-colors"
                        :class="tab === t.id ? 'bg-turquesa-deep border-turquesa-deep text-white' : 'border-line text-gray-300 hover:border-turquesa'">{{ t.label }}</button>
                </div>
                <div class="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
                    <router-link v-for="p in shown" :key="p.slug" :to="`/blog/${p.slug}`"
                        class="block bg-surface-2 border border-line hover:border-turquesa p-7 rounded-xl transition-colors">
                        <p class="font-semibold text-sm uppercase tracking-wider mb-2" :class="BLOG_TAGS[p.tag].color">{{ tx(BLOG_TAGS[p.tag].label) }}</p>
                        <h2 class="text-xl font-bold mb-2">{{ tx(p.title) }}</h2>
                        <p class="text-xs text-gray-500 mb-3">{{ fmtDate(p.date) }}</p>
                        <p class="text-gray-400">{{ tx(p.summary) }}</p>
                    </router-link>
                </div>
            </div>
        </main>
    </PublicShell>
</template>

<script setup>
import { computed, ref } from 'vue'
import PublicShell from '../../components/public/PublicShell.vue'
import { BLOG_TAGS, fmtDate, sortedPosts, tx } from '../../data/app/blog.js'
import { t as tr } from '../../i18n/index.js'

const tabs = [
    { id: 'todo', label: tr('js.BlogView.todo') },
    ...Object.entries(BLOG_TAGS).map(([id, t]) => ({ id, label: tx(t.label) })),
]
const tab = ref('todo')
const shown = computed(() => sortedPosts().filter((p) => tab.value === 'todo' || p.tag === tab.value))
</script>
