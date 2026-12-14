// Dibujo de cada marco del perfil (SVG, viewBox 0 0 100 100; el avatar ocupa el círculo central de radio 30).
// Lo usa components/ui/UserAvatar.vue. Contenido propio, sin datos del usuario: seguro para v-html.

const around = (n, fn) => Array.from({ length: n }, (_, i) => fn((360 / n) * i, i)).join('')

const ART = {
    jade: `<circle cx="50" cy="50" r="37" fill="none" stroke="#2bb59a" stroke-width="5"/>`,
    greca: `<circle cx="50" cy="50" r="36" fill="none" stroke="#e6f6f2" stroke-width="2.5"/>`
        + `<circle cx="50" cy="50" r="44" fill="none" stroke="#e6f6f2" stroke-width="2.5"/>`
        + around(16, (a) => `<g transform="rotate(${a} 50 50) translate(50 10) rotate(0)"><path d="M-3 2 v-4 h4 v2 h2" fill="none" stroke="#e6f6f2" stroke-width="1.8" stroke-linejoin="round"/></g>`),
    fuego: around(12, (a) => `<path d="M50 4 c3 5 6 7 6 11 a6 6 0 0 1 -12 0 c0 -4 3 -6 6 -11z" fill="#F97316" transform="rotate(${a} 50 50)"/>`
        + `<path d="M50 10 c1.5 3 3 4 3 6 a3 3 0 0 1 -6 0 c0-2 1.5-3 3-6z" fill="#FCD34D" transform="rotate(${a} 50 50)"/>`)
        + `<circle cx="50" cy="50" r="35" fill="none" stroke="#F97316" stroke-width="3"/>`,
    chimalli: around(10, (a) => `<path d="M50 5 l3 10 h-6z" fill="#9fcde2" transform="rotate(${a} 50 50)"/>`)
        + `<circle cx="50" cy="50" r="37" fill="none" stroke="#5aa9cc" stroke-width="5"/>`
        + `<circle cx="50" cy="50" r="37" fill="none" stroke="#9fcde2" stroke-width="1.2" stroke-dasharray="2 2.5"/>`,
    cacao: `<circle cx="50" cy="50" r="37" fill="none" stroke="#c98a4b" stroke-width="4"/>`
        + around(6, (a) => `<ellipse cx="50" cy="10" rx="4" ry="6.5" fill="#c98a4b" stroke="#6e3f1d" stroke-width="1" transform="rotate(${a} 50 50)"/>`),
    cempasuchil: around(14, (a) => `<ellipse cx="50" cy="12" rx="5.5" ry="8" fill="#f2a516" transform="rotate(${a.toFixed(1)} 50 50)"/>`)
        + around(14, (a) => `<ellipse cx="50" cy="15" rx="4" ry="6" fill="#f7c948" transform="rotate(${(a + 360 / 28).toFixed(1)} 50 50)"/>`),
    corazon: `<circle cx="50" cy="50" r="37" fill="none" stroke="#e0607e" stroke-width="4"/>`
        + around(8, (a) => `<path d="M50 17 s-5-3-5-6.5 a2.6 2.6 0 0 1 5-1.2 2.6 2.6 0 0 1 5 1.2 c0 3.5-5 6.5-5 6.5z" fill="#ff9db3" transform="rotate(${a} 50 50) translate(0 -8)"/>`),
    tonatiuh: around(24, (a, i) => i % 2
            ? `<rect x="48.6" y="13" width="2.8" height="5" rx="1.4" fill="#f2c14e" transform="rotate(${a} 50 50)"/>`
            : `<rect x="48.6" y="9" width="2.8" height="9" rx="1.4" fill="#f2c14e" transform="rotate(${a} 50 50)"/>`)
        + `<circle cx="50" cy="50" r="36" fill="none" stroke="#f2c14e" stroke-width="3.5"/>`
        + `<circle cx="50" cy="50" r="40.5" fill="none" stroke="#b8862a" stroke-width="1.5"/>`,
}

/** Marcos que existen (mismo orden que FrameService.ORDER en el back) */
export const FRAME_IDS = ['none', 'jade', 'greca', 'fuego', 'chimalli', 'cacao', 'cempasuchil', 'corazon', 'tonatiuh']

/** SVG interno del marco, o '' si no tiene dibujo (sin marco / desconocido). */
export function frameArt(id) {
    return ART[id] || ''
}
