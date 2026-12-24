// Páginas públicas (con o sin sesión). Se comparten con el prerender (src/entry-prerender.js),
// que genera su HTML al compilar para que Google las lea sin ejecutar JavaScript.
import { BLOG_POSTS } from '../data/app/blog.js'

export const SITE_URL = 'https://tlahtolcalli.netlify.app'

export const publicRoutes = [
    {
        path: '/',
        name: 'Landing',
        component: () => import('../views/public/LandingView.vue'),
        meta: {
            public: true,
            title: 'Tlahtolcalli · Aprende lenguas originarias de México',
            description: 'Tlahtolcalli es una app web gratuita para aprender lenguas originarias de México, como el náhuatl y el tének, con lecciones cortas, vocabulario y guía de pronunciación.',
        },
    },
    {
        // Portada en inglés (prerenderizada en inglés, con hreflang; ver scripts/prerender.mjs)
        path: '/en',
        name: 'LandingEn',
        component: () => import('../views/public/LandingView.vue'),
        meta: {
            public: true,
            lang: 'en',
            title: 'Tlahtolcalli · Learn Indigenous languages of Mexico',
            description: 'Tlahtolcalli is a free web app to learn Indigenous languages of Mexico, like Nahuatl and Tének, with short lessons, vocabulary and a pronunciation guide.',
        },
    },
    {
        // Portada en portugués de Brasil (prerenderizada en portugués, con hreflang)
        path: '/pt',
        name: 'LandingPt',
        component: () => import('../views/public/LandingView.vue'),
        meta: {
            public: true,
            lang: 'pt',
            title: 'Tlahtolcalli · Aprenda línguas indígenas do México',
            description: 'Tlahtolcalli é um app web gratuito para aprender línguas indígenas do México, como o náhuatl e o tének, com lições curtas, vocabulário e guia de pronúncia.',
        },
    },
    {
        path: '/como-se-usa',
        name: 'Guia',
        component: () => import('../views/public/GuideView.vue'),
        meta: {
            public: true,
            title: 'Cómo se usa · Tlahtolcalli',
            i18nTitle: 'GuideView.comoSeUsa',   // título de la pestaña en inglés o portugués (el de arriba es el del prerender en español)
            description: 'Guía paso a paso de Tlahtolcalli: crea tu cuenta, elige idioma, avanza por niveles y haz tus lecciones desde el navegador.',
        },
    },
    {
        path: '/novedades',
        name: 'Novedades',
        component: () => import('../views/public/ChangelogView.vue'),
        meta: {
            public: true,
            title: 'Novedades · Tlahtolcalli',
            i18nTitle: 'ChangelogView.novedades',   // título de la pestaña en inglés o portugués (el de arriba es el del prerender en español)
            description: 'Lo nuevo en Tlahtolcalli: cursos, funciones y mejoras de la app para aprender lenguas originarias de México.',
        },
    },
    {
        path: '/blog',
        name: 'Blog',
        component: () => import('../views/public/BlogView.vue'),
        meta: {
            public: true,
            title: 'Blog · Tlahtolcalli',
            i18nTitle: 'BlogView.blog',
            description: 'Cómo se arma cada curso de Tlahtolcalli, de qué fuentes sale y lo que vamos aprendiendo de cada lengua.',
        },
    },
    // Una página por entrada (src/data/app/blog.js), cada una prerenderizada con su título
    ...BLOG_POSTS.map((p) => ({
        path: `/blog/${p.slug}`,
        component: () => import('../views/public/BlogPostView.vue'),
        meta: { public: true, title: `${p.title.es} · Tlahtolcalli`, description: p.summary.es },
    })),
    {
        path: '/creditos',
        name: 'Creditos',
        component: () => import('../views/public/CreditsView.vue'),
        meta: {
            public: true,
            title: 'Créditos · Tlahtolcalli',
            i18nTitle: 'CreditsView.creditos',   // título de la pestaña en inglés o portugués (el de arriba es el del prerender en español)
            description: 'Las personas hablantes que dieron y revisaron el material de cada curso de Tlahtolcalli.',
        },
    },
    {
        path: '/privacidad',
        name: 'Privacidad',
        component: () => import('../views/public/PrivacyView.vue'),
        meta: {
            public: true,
            title: 'Aviso de privacidad · Tlahtolcalli',
            description: 'Qué datos personales guarda Tlahtolcalli, para qué los usa, con quién los comparte y cómo puedes borrarlos.',
        },
    },
    {
        path: '/terminos',
        name: 'Terminos',
        component: () => import('../views/public/TermsView.vue'),
        meta: {
            public: true,
            title: 'Términos del servicio · Tlahtolcalli',
            description: 'Condiciones para usar Tlahtolcalli, la app gratuita para aprender lenguas originarias de México.',
        },
    },
]
