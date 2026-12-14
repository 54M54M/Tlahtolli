<template>
    <PublicShell>
        <!-- Portada: texto a la izquierda, pantallas reales de la app inclinadas a la derecha -->
        <section class="portada relative overflow-hidden">
            <div class="container mx-auto px-4 relative z-10 py-10 md:py-0 md:min-h-[640px] flex items-center">
                <div class="md:w-1/2 md:pr-6">
                    <h1 class="text-4xl md:text-6xl font-bold mb-6 leading-tight text-balance">
                        {{ $t('LandingView.lenguasOriginariasDeMexicoPalabra') }}</h1>
                    <p class="text-lg md:text-xl mb-8 text-gray-400 max-w-xl">{{ $t('LandingView.tlahtolcalliEsUnaAppWeb') }}</p>
                    <div class="flex flex-col sm:flex-row gap-4">
                        <router-link :to="authStore.user ? '/app' : { query: { auth: 'register' } }"
                            class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-bold py-3 px-6 rounded-lg text-center transition-colors">
                            {{ authStore.user ? $t('LandingView.continuarAprendiendo') : $t('LandingView.empezarGratis') }}
                        </router-link>
                        <router-link v-if="!authStore.user" :to="{ query: { auth: 'login' } }"
                            class="border-2 border-line hover:border-turquesa text-gray-100 font-bold py-3 px-6 rounded-lg text-center transition-colors">
                            {{ $t('LandingView.yaTengoCuenta') }}
                        </router-link>
                        <a v-else href="/#idiomas" @click.prevent="scrollTo('idiomas')"
                            class="border-2 border-line hover:border-turquesa text-gray-100 font-bold py-3 px-6 rounded-lg text-center transition-colors">
                            {{ $t('LandingView.verIdiomasDisponibles') }}
                        </a>
                    </div>
                </div>
            </div>

            <!-- 3 columnas desfasadas, giradas en conjunto (capturas en public/landing/pantallas) -->
            <div class="telefonos relative h-[460px] md:h-auto md:absolute md:inset-y-0 md:right-0 md:w-[55%]"
                role="img" :aria-label="$t('LandingView.pantallasDeLaAppTlahtolcalli')">
                <div class="inclinado">
                    <div v-for="(col, c) in COLUMNAS" :key="c" class="columna" :style="{ '--y': ['-12%', '6%', '-22%'][c] }">
                        <div v-for="(sc, i) in col" :key="sc + i" class="tel">
                            <!-- 288 px para el teléfono (se ven a ~158 px), 432 px para pantallas densas o grandes -->
                            <img :src="`/landing/pantallas/${sc}-288.webp`"
                                :srcset="`/landing/pantallas/${sc}-288.webp 288w, /landing/pantallas/${sc}.webp 432w`"
                                sizes="(min-width: 1024px) 186px, 158px"
                                alt="" width="432" height="935" decoding="async"
                                :loading="c === 1 || i === 1 ? 'eager' : 'lazy'"
                                :fetchpriority="c === 1 && i === 1 ? 'high' : 'auto'">
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Qué significa el nombre (también ayuda a que Google encuentre las otras formas de escribirlo) -->
        <section id="nombre" class="py-14 md:py-16 px-4 scroll-mt-20">
            <div class="container mx-auto md:px-10 max-w-3xl text-center">
                <h2 class="text-2xl md:text-3xl font-bold mb-4">{{ $t('LandingView.queSignificaTlahtolcalli') }}</h2>
                <p class="text-lg mb-6">
                    {{ $t('LandingView.enNahuatl') }} <strong class="text-turquesa">{{ $t('LandingView.tlahtolli') }}</strong> {{ $t('LandingView.esPalabraOLenguaY') }}
                    <strong class="text-turquesa">{{ $t('LandingView.calli') }}</strong> {{ $t('LandingView.esCasa') }} <strong>{{ $t('LandingView.tlahtolcalli') }}</strong> {{ $t('LandingView.es') }}
                    <em>{{ $t('LandingView.laCasaDeLaPalabra') }}</em>{{ $t('LandingView.unLugarParaAprenderY') }}
                </p>
                <p class="text-sm text-gray-400">
                    {{ $t('LandingView.segunLaVarianteYLa') }}
                </p>
            </div>
        </section>

        <!-- Desafío y propuesta -->
        <section class="py-16 md:py-20 px-4 bg-surface-1">
            <div class="container mx-auto md:px-10 grid md:grid-cols-2 gap-8">
                <div class="bg-surface-2 border border-line p-8 rounded-xl">
                    <h2 class="text-2xl font-bold mb-6 text-grana">{{ $t('LandingView.elDesafio') }}</h2>
                    <ul class="space-y-4">
                        <li v-for="t in CHALLENGES" :key="t" class="flex gap-3">
                            <span class="mt-2 w-2 h-2 rounded-full bg-grana shrink-0"></span>
                            <p>{{ t }}</p>
                        </li>
                    </ul>
                </div>
                <div class="bg-surface-2 border border-line p-8 rounded-xl">
                    <h2 class="text-2xl font-bold mb-6 text-turquesa">{{ $t('LandingView.nuestraPropuesta') }}</h2>
                    <p class="text-lg mb-6">{{ $t('LandingView.unaAppGratuitaYGamificada') }}</p>
                    <p class="text-gray-400">{{ $t('LandingView.cadaVarianteSeEscribeCon') }}</p>
                </div>
            </div>
        </section>

        <!-- Características -->
        <section id="caracteristicas" class="py-16 md:py-20 px-4 scroll-mt-20">
            <div class="container mx-auto md:px-16">
                <h2 class="text-3xl md:text-4xl font-bold text-center mb-4">{{ $t('LandingView.caracteristicas') }}</h2>
                <p class="text-center text-gray-400 mb-12 max-w-2xl mx-auto">{{ $t('LandingView.loQueYaPuedesUsar') }}</p>
                <div class="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
                    <div v-for="f in FEATURES" :key="f.title" class="bg-surface-2 border border-line p-7 rounded-xl">
                        <p class="font-semibold text-sm uppercase tracking-wider mb-2" :class="f.color">{{ f.tag }}</p>
                        <h3 class="text-xl font-bold mb-3">{{ f.title }}</h3>
                        <p class="text-gray-400">{{ f.text }}</p>
                    </div>
                </div>
            </div>
        </section>

        <!-- Método -->
        <section id="metodo" class="py-16 md:py-20 px-4 bg-surface-1 scroll-mt-20">
            <div class="container mx-auto md:px-16">
                <h2 class="text-3xl md:text-4xl font-bold text-center mb-4">{{ $t('LandingView.comoSeAprende') }}</h2>
                <p class="text-center text-gray-400 mb-12 max-w-2xl mx-auto">{{ $t('LandingView.cadaIdiomaTiene6Niveles') }}</p>
                <ol class="grid md:grid-cols-2 gap-x-12 gap-y-8">
                    <li v-for="(l, i) in LEVELS" :key="l.title" class="flex gap-4">
                        <span class="shrink-0 w-9 h-9 rounded-lg text-surface-3 font-bold flex items-center justify-center"
                            :class="l.color">{{ i + 1 }}</span>
                        <div>
                            <h3 class="text-xl font-bold mb-1">{{ l.title }}</h3>
                            <p class="text-gray-400">{{ l.text }}</p>
                        </div>
                    </li>
                </ol>
            </div>
        </section>

        <!-- Idiomas y estado del proyecto -->
        <section id="idiomas" class="py-16 md:py-20 px-4 scroll-mt-20">
            <div class="container mx-auto md:px-16">
                <h2 class="text-3xl md:text-4xl font-bold text-center mb-4">{{ $t('LandingView.idiomasDisponibles') }}</h2>
                <p class="text-center text-gray-400 mb-12 max-w-2xl mx-auto">{{ $t('LandingView.tlahtolcalliEstaEnDesarrolloActivo') }}</p>
                <p class="bg-cempasuchil/10 border border-cempasuchil/40 text-gray-200 rounded-xl p-5 mb-10 max-w-3xl mx-auto text-center">
                    <strong class="text-cempasuchil">{{ $t('LandingView.sobreElContenido') }}</strong> {{ $t('LandingView.losCursosSeArmaronA') }} <a href="#colabora" @click.prevent="scrollTo('colabora')"
                    class="text-turquesa font-semibold hover:underline">{{ $t('LandingView.ayudanosACorregirlo') }}</a>.</p>
                <!-- Portada en inglés: las lecciones todavía se enseñan desde el español -->
                <p v-if="$i18n.locale === 'en'" class="text-sm text-gray-300 bg-surface-2 border border-line rounded-lg px-4 py-3 mb-6">{{ $t('LandingView.leccionesDesdeEspanol') }}</p>
                <div class="grid md:grid-cols-2 gap-6 mb-10">
                    <article v-for="c in COURSES" :key="c.name" class="bg-surface-2 border border-line rounded-xl p-7">
                        <div class="flex items-center justify-between gap-3 mb-4">
                            <h3 class="text-2xl font-bold">{{ c.name }}</h3>
                            <span class="text-xs font-semibold px-2.5 py-1 rounded-full whitespace-nowrap" :class="c.badge">{{ $t('LandingView.cursoEnDesarrollo') }}</span>
                        </div>
                        <p class="text-gray-400 mb-6">{{ c.text }}</p>
                        <dl class="grid grid-cols-2 sm:grid-cols-4 gap-4 text-center tabular-nums">
                            <div v-for="s in c.stats" :key="s[0]">
                                <dt class="text-xs text-gray-400 uppercase tracking-wider">{{ s[0] }}</dt>
                                <dd class="text-2xl font-bold font-display">{{ s[1] }}</dd>
                            </div>
                        </dl>
                    </article>
                </div>

                <div class="bg-surface-1 border border-line rounded-xl p-6 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
                    <div>
                        <h3 class="text-lg font-bold">{{ $t('LandingView.estadoDelServicio') }}</h3>
                        <p class="text-gray-400 text-sm">{{ $t('LandingView.disponibilidadDelServidorDeLa') }}</p>
                    </div>
                    <a href="https://stats.uptimerobot.com/iG8x8aeb43?utm_source=status_badge&utm_medium=referral"
                        target="_blank" rel="noopener" class="shrink-0 bg-white rounded-lg px-3 py-2">
                        <img src="https://badge.uptimerobot.com/psp/637355e694476be4e90904f07614a3f3.svg?style=logo&theme=dark"
                            :alt="$t('LandingView.estadoDelServidorDeTlahtolcalli')" height="24" loading="lazy">
                    </a>
                </div>
            </div>
        </section>

        <!-- Colabora -->
        <section id="colabora" class="py-16 md:py-20 px-4 scroll-mt-20">
            <div class="container mx-auto md:px-16">
                <h2 class="text-3xl md:text-4xl font-bold text-center mb-4">{{ $t('LandingView.colabora') }}</h2>
                <p class="text-center text-gray-400 mb-12 max-w-2xl mx-auto">{{ $t('LandingView.tlahtolcalliCreceConLaComunidad') }}</p>
                <div class="grid md:grid-cols-3 gap-6 mb-10">
                    <a v-for="c in COLLAB" :key="c.title" :href="`mailto:${MAIL}?subject=${encodeURIComponent(c.subject)}`"
                        class="block bg-surface-2 border border-line hover:border-turquesa p-7 rounded-xl transition-colors">
                        <p class="font-semibold text-sm uppercase tracking-wider mb-2" :class="c.color">{{ c.tag }}</p>
                        <h3 class="text-xl font-bold mb-3">{{ c.title }}</h3>
                        <p class="text-gray-400">{{ c.text }}</p>
                    </a>
                </div>
                <p class="text-center text-gray-400">{{ $t('LandingView.escribenosA') }}
                    <a :href="`mailto:${MAIL}`" class="text-turquesa font-semibold hover:underline break-all">{{ MAIL }}</a></p>
                <!-- Apoya el proyecto (Ko-fi; no se muestra mientras no haya enlace) -->
                <SupportCard class="max-w-md mx-auto mt-10" />
            </div>
        </section>

        <!-- Llamado final -->
        <section class="py-16 md:py-20 px-4 bg-surface-1">
            <div class="container mx-auto text-center">
                <div class="escalon justify-center mx-auto w-max mb-8" aria-hidden="true">
                    <span class="h-4 bg-turquesa"></span><span class="h-8 bg-turquesa"></span><span
                        class="h-12 bg-azul-maya"></span><span class="h-16 bg-cempasuchil"></span><span
                        class="h-12 bg-grana"></span><span class="h-8 bg-barro"></span><span class="h-4 bg-barro"></span>
                </div>
                <h2 class="text-3xl md:text-4xl font-bold mb-4">{{ authStore.user ? $t('LandingView.sigueAprendiendo') : $t('LandingView.empiezaHoy') }}</h2>
                <p class="text-lg mb-8 max-w-xl mx-auto text-gray-400">{{ $t('LandingView.creaTuCuentaEligeTu') }}</p>
                <router-link :to="authStore.user ? '/app' : { query: { auth: 'register' } }"
                    class="inline-block bg-turquesa-deep hover:bg-turquesa-deeper text-white font-bold py-3 px-8 rounded-lg transition-colors">
                    {{ authStore.user ? $t('LandingView.continuarAprendiendo') : $t('LandingView.crearMiCuenta') }}
                </router-link>
            </div>
        </section>
    </PublicShell>
</template>

<script setup>
import { onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import PublicShell from '../../components/public/PublicShell.vue'
import SupportCard from '../../components/app/SupportCard.vue'
import { t as tr } from '../../i18n/index.js'

const authStore = useAuthStore()
const route = useRoute()
const router = useRouter()
const MAIL = 'contacto.tlahtolcalli@gmail.com'

const scrollTo = (id) => document.getElementById(id)?.scrollIntoView({ behavior: 'smooth' })

// Si llegó con /#seccion desde otra página
// "/#guia" (enlaces viejos a la sección) ahora es su propia página
onMounted(() => {
    if (route.hash === '#guia') return router.replace('/como-se-usa')
    if (route.hash) setTimeout(() => scrollTo(route.hash.slice(1)), 50)
})

// Pantallas de la portada, por columna (capturas en public/landing/pantallas)
// nhn = náhuatl central · hus = tének
const COLUMNAS = [
    ['hus-glosario', 'nhn-nivel', 'hus-estadisticas'],
    ['hus-leccion-correcta', 'nhn-leccion-correcta', 'hus-nivel1'],
    ['nhn-glosario', 'nhn-inicio', 'hus-inicio'],
]

const CHALLENGES = [
    tr('js.LandingView.mexicoTiene68AgrupacionesLinguisticas'),
    tr('js.LandingView.hayPocosRecursosDigitalesPara'),
    tr('js.LandingView.muchasPersonasJovenesYaNo'),
]

const FEATURES = [
    { tag: tr('js.LandingView.tagProgreso'), color: 'text-cempasuchil', title: tr('js.LandingView.aprendizajeGamificado'), text: tr('js.LandingView.xpRachasEnergiaYLogros') },
    { tag: tr('js.LandingView.tagGlosario'), color: 'text-azul-maya', title: tr('js.LandingView.diccionarioYSilabario'), text: tr('js.LandingView.cadaPalabraConTraduccionSilabas') },
    { tag: tr('js.LandingView.tagEscritura'), color: 'text-barro', title: tr('js.LandingView.unaNormaPorVariante'), text: tr('js.LandingView.reglasDeEscrituraDocumentadasDigrafos') },
    { tag: tr('js.LandingView.tagNiveles'), color: 'text-grana', title: tr('js.LandingView.progresionPorUnidades'), text: tr('js.LandingView.lasUnidadesSeDesbloqueanAl') },
    { tag: tr('js.LandingView.tagPronunciacion'), color: 'text-turquesa', title: tr('js.LandingView.escuchaYLeeEnVoz'), text: tr('js.LandingView.guiaSilabaPorSilabaY') },
    { tag: tr('js.LandingView.tagAcceso'), color: 'text-cempasuchil', title: tr('js.LandingView.gratisEnCualquierPantalla'), text: tr('js.LandingView.funcionaEnElNavegadorDel') },
]

const LEVELS = [
    { color: 'bg-turquesa', title: tr('js.LandingView.saludaYPresentate'), text: tr('js.LandingView.saludosDespedidasTuNombreY') },
    { color: 'bg-azul-maya', title: tr('js.LandingView.describeATuFamilia'), text: tr('js.LandingView.pronombresParentescoYAdjetivos') },
    { color: 'bg-cempasuchil', title: tr('js.LandingView.pideYDaInformacion'), text: tr('js.LandingView.preguntasLugaresNecesidadesYNumeros') },
    { color: 'bg-grana', title: tr('js.LandingView.hablaEnElTiempo'), text: tr('js.LandingView.ayerHoyYMananaPasado') },
    { color: 'bg-barro', title: tr('js.LandingView.describeTuDia'), text: tr('js.LandingView.rutinasComidaYPartesDel') },
    { color: 'bg-turquesa', title: tr('js.LandingView.expresaTusGustos'), text: tr('js.LandingView.loQueTeGustaLo') },
]

const COURSES = [
    {
        name: tr('js.LandingView.nahuatlCentral'), badge: 'bg-turquesa/15 text-turquesa',
        text: tr('js.LandingView.varianteNhnEscritaEnOrtografia'),
        stats: [[tr('js.LandingView.statNiveles'), 6], [tr('js.LandingView.statUnidades'), 36], [tr('js.LandingView.statPalabras'), 195], [tr('js.LandingView.statEjercicios'), 216]],
    },
    {
        name: tr('js.LandingView.tenek'), badge: 'bg-azul-maya/15 text-azul-maya',
        text: tr('js.LandingView.varianteHusDeSanLuis'),
        stats: [[tr('js.LandingView.statNiveles'), 6], [tr('js.LandingView.statUnidades'), 36], [tr('js.LandingView.statPalabras'), 175], [tr('js.LandingView.statEjercicios'), 216]],
    },
]

const COLLAB = [
    { tag: tr('js.LandingView.tagRevisar'), color: 'text-turquesa', title: tr('js.LandingView.corrigeUnaPalabra'), subject: '[Revisar] Corrección de contenido' /* i18n-ok: asunto para el buzón del proyecto */, text: tr('js.LandingView.encontrasteUnaTraduccionEscrituraO') },
    { tag: tr('js.LandingView.tagProponer'), color: 'text-cempasuchil', title: tr('js.LandingView.sumaTuLenguaOVariante'), subject: '[Proponer] Propuesta de idioma', text: tr('js.LandingView.siHablasUnaLenguaO') },
    { tag: tr('js.LandingView.tagReportar'), color: 'text-grana', title: tr('js.LandingView.algoNoFunciona'), subject: '[Reportar] Reporte de error', text: tr('js.LandingView.cuentanosQuePasoEnQue') },
]
</script>

<style scoped>
/* Motivo escalonado (greca xicalcoliuhqui): el único patrón de la marca */
.escalon { display: grid; grid-template-columns: repeat(7, 16px); gap: 8px; align-items: end; }
.escalon span { display: block; width: 16px; border-radius: 2px; }
.text-balance { text-wrap: balance; }

/* Portada */
.portada {
    background:
        radial-gradient(45% 60% at 80% 25%, rgb(var(--turquesa) / .16), transparent 70%),
        radial-gradient(40% 50% at 70% 100%, rgb(var(--cempasuchil) / .10), transparent 70%);
}
.telefonos {
    /* los teléfonos se desvanecen hacia el texto (escritorio) y hacia abajo (móvil) */
    -webkit-mask-image: linear-gradient(to bottom, transparent, #000 14%, #000 72%, transparent);
            mask-image: linear-gradient(to bottom, transparent, #000 14%, #000 72%, transparent);
}
@media (min-width: 768px) {
    .telefonos {
        -webkit-mask-image: linear-gradient(to right, transparent 0, transparent 6%, #000 36%);
                mask-image: linear-gradient(to right, transparent 0, transparent 6%, #000 36%);
    }
}
.inclinado {
    position: absolute; left: 50%; top: 50%;
    display: flex; gap: 22px; width: max-content;
    transform: translate(-46%, -50%) rotate(-18deg);
}
.columna { display: flex; flex-direction: column; gap: 22px; transform: translateY(var(--y)); }
.tel {
    width: 170px; padding: 6px; background: #0b0f10; border-radius: 26px;
    box-shadow: 0 24px 40px -18px rgba(0, 0, 0, .8), inset 0 0 0 1.5px #2a3336;
}
.tel img { display: block; width: 100%; height: auto; border-radius: 20px; }
@media (min-width: 1024px) { .tel { width: 200px; border-radius: 30px; padding: 7px; } .tel img { border-radius: 23px; } }

</style>
