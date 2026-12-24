<template>
    <!-- Blog: entradas sobre cómo se arma cada curso (src/data/app/blog.js) -->
    <PublicShell>
        <main class="px-4 py-12 md:py-16">
            <div class="container mx-auto md:px-16">
                <h1 class="text-4xl md:text-5xl font-bold mb-3">{{ $t('BlogView.blog') }}</h1>
                <p class="text-gray-400 mb-8 max-w-2xl">{{ $t('BlogView.descripcion') }}</p>
                <!-- La entrada más reciente, destacada -->
                <router-link v-if="featured" :to="`/blog/${featured.slug}`" class="group grid md:grid-cols-2 gap-8 items-center mb-14">
                    <div class="order-2 md:order-1">
                        <p class="text-xs font-semibold uppercase tracking-wider text-gray-400 mb-4">
                            <span :class="BLOG_TAGS[featured.tag].color">{{ tx(BLOG_TAGS[featured.tag].label) }}</span> · {{ fmtDate(featured.date) }}</p>
                        <h2 class="text-3xl md:text-5xl font-bold text-turquesa leading-tight mb-5">{{ tx(featured.title) }}</h2>
                        <p class="text-gray-300 text-lg mb-6">{{ tx(featured.summary) }}</p>
                        <span class="inline-block border-2 border-line group-hover:border-turquesa text-gray-100 font-bold py-2.5 px-6 rounded-lg transition-colors">{{ $t('BlogView.leerMas') }}</span>
                    </div>
                    <div class="order-1 md:order-2 h-56 md:h-80 rounded-2xl flex items-end justify-center overflow-hidden" :class="featured.cover.bg">
                        <img :src="coverImg(featured.cover.img)" alt="" class="h-48 md:h-72 w-auto object-contain">
                    </div>
                </router-link>

                <div class="flex gap-2 mb-8" role="tablist">
                    <button v-for="t in tabs" :key="t.id" type="button" role="tab" :aria-selected="tab === t.id" @click="tab = t.id"
                        class="px-4 py-1.5 rounded-full border text-sm font-semibold transition-colors"
                        :class="tab === t.id ? 'bg-turquesa-deep border-turquesa-deep text-white' : 'border-line text-gray-300 hover:border-turquesa'">{{ t.label }}</button>
                </div>
                <div class="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
                    <router-link v-for="p in shown" :key="p.slug" :to="`/blog/${p.slug}`"
                        class="block bg-surface-2 border border-line hover:border-turquesa rounded-xl overflow-hidden transition-colors">
                        <div class="h-44 flex items-end justify-center" :class="p.cover.bg">
                            <img :src="coverImg(p.cover.img)" alt="" class="h-40 w-auto object-contain" loading="lazy">
                        </div>
                        <div class="p-7">
                        <p class="font-semibold text-sm uppercase tracking-wider mb-2" :class="BLOG_TAGS[p.tag].color">{{ tx(BLOG_TAGS[p.tag].label) }}</p>
                        <h2 class="text-xl font-bold mb-2">{{ tx(p.title) }}</h2>
                        <p class="text-xs text-gray-500 mb-3">{{ fmtDate(p.date) }}</p>
                        <p class="text-gray-400">{{ tx(p.summary) }}</p>
                        </div>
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
import { toch } from '../../data/app/toch.js'

// Portada: Toch (src/assets/pet) o un personaje de los ejercicios (src/assets/exercises)
const PERSONAJES = import.meta.glob('../../assets/exercises/*-true.webp', { eager: true, import: 'default' })
const coverImg = (img) => {
    const [kind, name] = img.split(':')
    return kind === 'toch' ? toch(name) : PERSONAJES[`../../assets/exercises/${name}-true.webp`]
}

const tabs = [
    { id: 'todo', label: tr('js.BlogView.todo') },
    ...Object.entries(BLOG_TAGS).map(([id, t]) => ({ id, label: tx(t.label) })),
]
const tab = ref('todo')
const featured = computed(() => sortedPosts()[0] || null)
// Abajo, las demás (la destacada no se repite)
const shown = computed(() => sortedPosts().slice(1).filter((p) => tab.value === 'todo' || p.tag === tab.value))
</script>
