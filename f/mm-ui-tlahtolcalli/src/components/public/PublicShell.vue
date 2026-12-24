<template>
    <!-- Marco de las páginas públicas: encabezado, pie, navegación móvil y modal de cuenta -->
    <div class="min-h-screen bg-surface-3 text-gray-100 font-sans select-text overflow-x-hidden pb-16 md:pb-0">
        <header class="sticky top-0 z-50 bg-surface-3/90 backdrop-blur-sm border-b border-line">
            <div class="container mx-auto px-4 py-4 flex justify-between items-center gap-4">
                <router-link to="/" class="flex items-center gap-2 shrink-0">
                    <img src="/android-chrome-192x192.png" alt="" class="w-9 h-9">
                    <span class="text-xl font-bold font-display">{{ $t('PublicShell.tlahtolcalli') }}</span>
                </router-link>

                <nav class="hidden md:flex items-center gap-5 lg:gap-6 xl:gap-8 text-gray-400 whitespace-nowrap">
                    <template v-for="s in SECTIONS" :key="s.id">
                        <router-link v-if="s.to" :to="s.to" class="nav-item hover:text-gray-100" :class="s.from" active-class="text-gray-100">{{ s.label }}</router-link>
                        <a v-else :href="`/#${s.id}`" @click="goSection($event, s.id)" class="nav-item hover:text-gray-100" :class="s.from">{{ s.label }}</a>
                    </template>
                    <AccountButtons />
                    <LangMenu to-landing />
                </nav>

                <div class="md:hidden">
                    <AccountButtons compact />
                </div>
            </div>
        </header>

        <slot />

        <!-- Pie: marca y columnas de enlaces; en el teléfono todo va apilado y centrado arriba -->
        <footer class="border-t border-line bg-black/20 px-4 pt-10 pb-8">
            <div class="container mx-auto">
                <router-link to="/" class="flex items-center gap-2 justify-center md:justify-start">
                    <img src="/android-chrome-192x192.png" alt="" class="w-8 h-8">
                    <span class="text-lg font-bold font-display">{{ $t('PublicShell.tlahtolcalli') }}</span>
                </router-link>
                <p class="mt-2 text-sm text-gray-400 text-center md:text-left">
                    {{ $t('PublicShell.lenguasOriginariasDeMexicoPalabra') }}
                </p>

                <div class="mt-8 grid grid-cols-1 md:grid-cols-5 gap-x-6 gap-y-6">
                    <section v-for="col in footer" :key="col.title">
                        <h2 class="text-xs font-semibold tracking-wider uppercase text-gray-400 mb-2 md:mb-3">{{ col.title }}</h2>
                        <ul>
                            <li v-for="l in col.links" :key="l.label">
                                <router-link v-if="l.to" :to="l.to" class="pie-link">{{ l.label }}</router-link>
                                <a v-else-if="l.section" :href="`/#${l.section}`" @click="goSection($event, l.section)"
                                    class="pie-link">{{ l.label }}</a>
                                <a v-else :href="l.href" class="pie-link"
                                    v-bind="l.href.startsWith('http') ? { target: '_blank', rel: l.rel || 'noopener' } : {}">{{ l.label }}</a>
                            </li>
                        </ul>
                    </section>
                </div>

                <div class="mt-10 pt-6 border-t border-line flex flex-col-reverse md:flex-row gap-4 items-center justify-between">
                    <p class="text-sm text-gray-400 text-center md:text-left">
                        {{ $t('PublicShell.n0TlahtolcalliProyectoIndependiente', [year]) }}
                    </p>
                    <div class="flex items-center gap-5 text-gray-400">
                        <!-- Portada en los otros idiomas (/, /en y /pt) -->
                        <span class="flex items-center gap-3 text-sm">
                            <span aria-hidden="true">🌐</span>
                            <a v-for="l in otherLangs" :key="l" :href="landingPath(l)" :hreflang="l" :lang="l" class="hover:text-gray-100"
                                @click.prevent="switchLang(l)">{{ LANG_NAMES[l] }}</a>
                        </span>
                        <a href="https://x.com/tlahtolcalli" target="_blank" rel="noopener me" :aria-label="$t('PublicShell.tlahtolcalliEnX')"
                            class="hover:text-gray-100">
                            <svg viewBox="0 0 24 24" class="w-5 h-5" fill="currentColor" aria-hidden="true">
                                <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
                            </svg>
                        </a>
                        <a href="https://www.facebook.com/people/Tlahtolcalli/61597240434791/" target="_blank" rel="noopener me" :aria-label="$t('PublicShell.tlahtolcalliEnFacebook')"
                            class="hover:text-gray-100">
                            <svg viewBox="0 0 24 24" class="w-5 h-5" fill="currentColor" aria-hidden="true">
                                <path d="M9.101 23.691v-7.98H6.627v-3.667h2.474v-1.58c0-4.085 1.848-5.978 5.858-5.978.401 0 .955.042 1.468.103a8.68 8.68 0 0 1 1.141.195v3.325a8.623 8.623 0 0 0-.653-.036 26.805 26.805 0 0 0-.733-.009c-.707 0-1.259.096-1.675.309a1.686 1.686 0 0 0-.679.622c-.258.42-.374.995-.374 1.752v1.297h3.919l-.386 2.103-.287 1.564h-3.246v8.245C19.396 23.238 24 18.179 24 12.044c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.628 3.874 10.35 9.101 11.647Z" />
                            </svg>
                        </a>
                        <a :href="`mailto:${MAIL}`" :aria-label="$t('PublicShell.escribenosPorCorreo')" class="hover:text-gray-100">
                            <svg viewBox="0 0 24 24" class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2"
                                stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <rect x="3" y="5" width="18" height="14" rx="2" />
                                <path d="m3 7 9 6 9-6" />
                            </svg>
                        </a>
                        <a href="https://stats.uptimerobot.com/iG8x8aeb43" target="_blank" rel="noopener"
                            :aria-label="$t('PublicShell.estadoDelServicio')" class="hover:text-gray-100">
                            <svg viewBox="0 0 24 24" class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2"
                                stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M3 12h4l3-8 4 16 3-8h4" />
                            </svg>
                        </a>
                    </div>
                </div>
            </div>
        </footer>

        <!-- Navegación inferior (móvil) -->
        <nav class="md:hidden fixed bottom-0 inset-x-0 z-20 bg-surface-3 border-t border-line">
            <div class="flex justify-between py-2 px-2">
                <template v-for="(s, i) in MOBILE.map((id) => SECTIONS.find((x) => x.id === id))" :key="s.id">
                    <!-- Idioma al centro de la barra -->
                    <div v-if="i === 2" class="flex-1 flex items-center justify-center"><LangMenu bar to-landing /></div>
                    <router-link v-if="s.to" :to="s.to" class="mnav text-gray-400 hover:text-gray-100"
                        active-class="!text-gray-100">
                        <component :is="s.icon" class="w-5 h-5" aria-hidden="true" />{{ s.label }}
                    </router-link>
                    <a v-else :href="`/#${s.id}`" @click="goSection($event, s.id)" class="mnav text-gray-400 hover:text-gray-100">
                        <component :is="s.icon" class="w-5 h-5" aria-hidden="true" />{{ s.label }}
                    </a>
                </template>
                <router-link :to="authStore.user ? '/app' : { query: { auth: 'register' } }"
                    class="mnav text-turquesa font-semibold">
                    <Rocket class="w-5 h-5" aria-hidden="true" />{{ authStore.user ? $t('PublicShell.continuar') : $t('PublicShell.empezar') }}
                </router-link>
            </div>
        </nav>

        <AuthModal />
    </div>
</template>

<script setup>
import { computed, h, onMounted, ref } from 'vue'
import { HeartHandshake, Languages, Rocket, Sparkles } from 'lucide-vue-next'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import AuthModal from './AuthModal.vue'
import LangMenu from '../app/LangMenu.vue'
import UserAvatar from '../ui/UserAvatar.vue'
import { t as tr, setLang, lang as i18nLocale, LANGS, landingPath } from '../../i18n/index.js'
import { fallbackCourses, loadLandingCourses } from '../../data/app/landingCourses.js'

// Menú de arriba: en pantallas medianas solo caben algunas (from = desde qué ancho se muestran)
const SECTIONS = [
    { id: 'idiomas', label: tr('js.PublicShell.idiomas'), icon: Languages },
    { id: 'caracteristicas', label: tr('js.PublicShell.caracteristicas'), icon: Sparkles },
    // Móvil: Créditos en lugar de Método (Método sigue en escritorio y en el pie)
    { id: 'metodo', label: tr('js.PublicShell.metodo'), desktopOnly: true, from: 'hidden lg:inline' },
    { id: 'guia', label: tr('js.PublicShell.comoSeUsa'), to: '/como-se-usa', desktopOnly: true, from: 'hidden xl:inline' },
    { id: 'colabora', label: tr('js.PublicShell.colabora'), from: 'hidden xl:inline' },
    { id: 'blog', label: tr('js.PublicShell.blog'), to: '/blog', desktopOnly: true, from: 'hidden lg:inline' },
    { id: 'creditos', label: tr('js.PublicShell.creditos'), to: '/creditos', icon: HeartHandshake },
]

// Barra inferior del teléfono: Características · Créditos · Idiomas (+ Empezar)
const MOBILE = ['caracteristicas', 'creditos', 'idiomas']

const MAIL = 'contacto.tlahtolcalli@gmail.com'
const mail = (subject) => `mailto:${MAIL}?subject=${encodeURIComponent(subject)}`

// Columnas del pie (asuntos con etiqueta para los filtros de Gmail: doc/gmail)
const FOOTER = [
    { title: tr('js.PublicShell.app'), links: [
        { label: tr('js.PublicShell.inicio'), to: '/' },
        { label: tr('js.PublicShell.caracteristicas'), section: 'caracteristicas' },
        { label: tr('js.PublicShell.metodo'), section: 'metodo' },
        { label: tr('js.PublicShell.comoSeUsa'), to: '/como-se-usa' },
        { label: tr('js.PublicShell.crearCuenta'), to: { path: '/', query: { auth: 'register' } } },
        { label: tr('js.PublicShell.iniciarSesion'), to: { path: '/', query: { auth: 'login' } } },
    ] },
    { title: tr('js.PublicShell.idiomas'), links: [] },   // los cursos publicados (abajo, en footer)
    { title: tr('js.PublicShell.colabora'), links: [
        { label: tr('js.PublicShell.corrigeUnaPalabra'), href: mail('[Revisar] Corrección de contenido') }, // i18n-ok: asunto para el buzón del proyecto
        { label: tr('js.PublicShell.sumaTuLenguaOVariante'), href: mail('[Proponer] Propuesta de idioma') },
        { label: tr('js.PublicShell.reportaUnError'), href: mail('[Reportar] Reporte de error') },
        { label: tr('js.PublicShell.contacto'), href: `mailto:${MAIL}` },
    ] },
    { title: tr('js.PublicShell.recursos'), links: [
        { label: tr('js.PublicShell.blog'), to: '/blog' },
        { label: tr('js.PublicShell.novedades'), to: '/novedades' },
        { label: tr('js.PublicShell.creditos'), to: '/creditos' },
        { label: tr('js.PublicShell.estadoDelServicio'), href: 'https://stats.uptimerobot.com/iG8x8aeb43' },
        { label: 'X · @tlahtolcalli', href: 'https://x.com/tlahtolcalli', rel: 'noopener me' },
        { label: 'Facebook · Tlahtolcalli', href: 'https://www.facebook.com/people/Tlahtolcalli/61597240434791/', rel: 'noopener me' },
    ] },
    { title: tr('js.PublicShell.legal'), links: [
        { label: tr('js.PublicShell.avisoDePrivacidad'), to: '/privacidad' },
        { label: tr('js.PublicShell.terminosDeUso'), to: '/terminos' },
    ] },
]

// Idiomas del pie: los cursos publicados (los mismos de la portada, de la base; mientras llegan, los del build)
const courses = ref(fallbackCourses())
onMounted(async () => { const rows = await loadLandingCourses(); if (rows) courses.value = rows })
const footer = computed(() => FOOTER.map(col => col.title === tr('js.PublicShell.idiomas')
    ? { ...col, links: courses.value.map(c => ({ label: c.name, section: 'idiomas' })) }
    : col))

const authStore = useAuthStore()
const route = useRoute()
const router = useRouter()
const year = new Date().getFullYear()

// Cambio de idioma desde el pie: se guarda como elección de la persona y abre la portada en ese idioma
// Cada idioma con su propio nombre (así lo reconoce quien lo habla)
const LANG_NAMES = { es: 'Español', en: 'English', pt: 'Português' }   // i18n-ok: nombres propios de cada idioma
const otherLangs = computed(() => LANGS.filter((l) => l !== i18nLocale()))
function switchLang(l) {
    setLang(l, { reload: false })
    window.location.assign(landingPath(l))
}

// En la portada se desplaza a la sección; desde otra página, va a la portada y luego a la sección
function goSection(e, id) {
    e.preventDefault()
    if (route.name === 'Landing') document.getElementById(id)?.scrollIntoView({ behavior: 'smooth' })
    else router.push({ path: '/', hash: `#${id}` })
}

// Botones de cuenta: sin sesión abren el modal; con sesión llevan a la app
const btn = 'bg-turquesa-deep hover:bg-turquesa-deeper text-white font-semibold rounded-lg transition-colors'
const AccountButtons = (props) => {
    const compact = props.compact
    if (authStore.user) {
        return h(RouterLink, { to: '/app', class: `${btn} flex items-center gap-2 ${compact ? 'py-1.5 pl-1.5 pr-3 text-sm' : 'py-2 pl-2 pr-4'}` },
            () => [h(UserAvatar, { name: authStore.user.username, size: compact ? 28 : 32 }),
                compact ? tr('js.PublicShell.continuar') : tr('js.PublicShell.continuarAprendiendo')])
    }
    return h('div', { class: `flex items-center ${compact ? 'gap-3' : 'gap-6'}` }, [
        h(RouterLink, { to: { query: { auth: 'login' } }, class: `text-gray-100 hover:text-turquesa font-semibold ${compact ? 'text-sm' : ''}` },
            () => (compact ? tr('js.PublicShell.entrar') : tr('js.PublicShell.iniciarSesion'))),
        h(RouterLink, { to: { query: { auth: 'register' } }, class: `${btn} ${compact ? 'py-2 px-3 text-sm' : 'py-2 px-4'}` },
            () => (compact ? tr('js.PublicShell.empezar') : tr('js.PublicShell.empezarGratis'))),
    ])
}
AccountButtons.props = { compact: Boolean }
</script>

<style scoped>
.mnav {
    flex: 1 1 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 2px;
    padding: 6px 0 4px;
    font-size: 11px;
    line-height: 1.2;
}
.pie-link { display: block; padding: 0.45rem 0.5rem; margin-left: -0.5rem; border-radius: 0.375rem; font-size: 0.875rem; font-weight: 600; color: rgb(243 244 246); }
.pie-link:hover { color: rgb(var(--turquesa)); }
.nav-item { position: relative; }
.nav-item::after {
    content: ''; position: absolute; bottom: -6px; left: 0; width: 0; height: 2px;
    background: rgb(var(--turquesa)); transition: width .3s;
}
.nav-item:hover::after { width: 100%; }
@media (prefers-reduced-motion: reduce) { .nav-item::after { transition: none; } }
</style>
