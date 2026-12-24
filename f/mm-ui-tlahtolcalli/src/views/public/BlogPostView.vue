<template>
    <!-- Entrada del blog: secciones, tablas y referencias (src/data/app/blog.js) -->
    <PublicShell>
        <main class="px-4 py-12 md:py-16">
            <article v-if="post" class="doc container mx-auto max-w-3xl">
                <router-link to="/blog" class="text-sm text-turquesa font-semibold hover:underline">‹ {{ $t('BlogView.blog') }}</router-link>
                <span class="block font-semibold text-sm uppercase tracking-wider mt-6 mb-3" :class="BLOG_TAGS[post.tag].color">{{ tx(BLOG_TAGS[post.tag].label) }}</span>
                <h1 class="text-4xl md:text-5xl font-bold mb-4">{{ tx(post.title) }}</h1>
                <p class="text-sm text-gray-400 mb-8">{{ fmtDate(post.date) }}</p>
                <section v-for="(s, i) in post.sections" :key="i">
                    <h2>{{ tx(s.h) }}</h2>
                    <p v-for="(x, j) in s.p || []" :key="j">{{ tx(x) }}</p>
                    <div v-if="s.table" class="overflow-x-auto">
                        <table>
                            <thead><tr><th v-for="(c, j) in s.table.head" :key="j">{{ tx(c) }}</th></tr></thead>
                            <tbody><tr v-for="(r, j) in s.table.rows" :key="j"><td v-for="(c, k) in r" :key="k">{{ tx(c) }}</td></tr></tbody>
                        </table>
                    </div>
                    <ul v-if="s.list" class="list"><li v-for="(x, j) in s.list" :key="j">{{ tx(x) }}</li></ul>
                </section>
                <section v-if="post.refs.length" class="bg-surface-2 border border-line rounded-xl p-5 md:p-6 mt-10">
                    <h2 class="!mt-0">{{ $t('BlogView.referencias') }}</h2>
                    <ol class="list-decimal pl-5 space-y-2"><li v-for="(r, j) in post.refs" :key="j">{{ tx(r) }}</li></ol>
                </section>
            </article>
        </main>
    </PublicShell>
</template>

<script setup>
import { computed, watchEffect } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import PublicShell from '../../components/public/PublicShell.vue'
import { BLOG_TAGS, fmtDate, postBySlug, tx } from '../../data/app/blog.js'

const route = useRoute()
const router = useRouter()
const post = computed(() => postBySlug(route.params.slug || route.path.split('/').pop()))
// Entrada que no existe: de vuelta al blog
watchEffect(() => { if (!post.value) router.replace('/blog') })
</script>

<style scoped>
.doc h2 { font-size: 1.375rem; font-weight: 700; margin: 2.5rem 0 .75rem; }
.doc p, .doc li { color: #c9cfc9; line-height: 1.7; }
.doc p + p { margin-top: .75rem; }
.doc ul.list { list-style: disc; padding-left: 1.25rem; margin: .75rem 0; }
.doc ul.list li + li { margin-top: .35rem; }
.doc table { width: 100%; border-collapse: collapse; margin: .75rem 0; font-size: .95rem; }
.doc th, .doc td { text-align: left; padding: .6rem .75rem; border-bottom: 1px solid rgb(var(--line)); vertical-align: top; }
.doc th { color: #ece6da; font-weight: 600; background: rgb(var(--surface-1)); }
.doc td { color: #c9cfc9; }
</style>
