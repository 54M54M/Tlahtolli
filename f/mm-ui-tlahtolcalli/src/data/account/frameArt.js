// Dibujo de cada marco del perfil (SVG, viewBox 0 0 100 100; el avatar ocupa el círculo central de radio 30).
// Estilo de juego: aro grueso con degradado y adornos que pueden salir del cuadro (el svg tiene overflow visible).
// Lo usa components/ui/UserAvatar.vue. Contenido propio, sin datos del usuario: seguro para v-html.
const R = (n, f) => Array.from({ length: n }, (_, i) => f((360 / n) * i, i)).join('')
const ring = (id, c1, c2, c3, r = 37, w = 7) =>
    `<defs><linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${c1}"/><stop offset=".55" stop-color="${c2}"/><stop offset="1" stop-color="${c3}"/></linearGradient></defs>`
    + `<circle cx="50" cy="50" r="${r}" fill="none" stroke="#0b1418" stroke-opacity=".55" stroke-width="${w + 2.4}"/>`
    + `<circle cx="50" cy="50" r="${r}" fill="none" stroke="url(#${id})" stroke-width="${w}"/>`
    + `<circle cx="50" cy="50" r="${r - w / 2 + .6}" fill="none" stroke="#fff" stroke-opacity=".28" stroke-width="1"/>`
    + `<circle cx="50" cy="50" r="${r + w / 2 - .6}" fill="none" stroke="#000" stroke-opacity=".25" stroke-width="1"/>`
const leaf = (x, y, a, s, c1, c2) => `<g transform="translate(${x} ${y}) rotate(${a}) scale(${s})"><path d="M0 0 C4 -3 9 -3 12 0 C9 3 4 3 0 0Z" fill="${c1}"/><path d="M0 0 L11 0" stroke="${c2}" stroke-width=".6"/></g>`
const gem = (x, y, s, c1, c2) => `<g transform="translate(${x} ${y}) scale(${s})"><path d="M0 -5 L4.5 0 L0 5 L-4.5 0Z" fill="${c1}" stroke="#fff6" stroke-width=".6"/><path d="M0 -5 L1.6 0 L0 5 L-1.6 0Z" fill="${c2}" opacity=".7"/><circle cx="-1.2" cy="-2" r=".9" fill="#fff" opacity=".8"/></g>`

const ART = {
    // Jade: aro de jade con cuentas y un disco (pendiente) abajo
    jade: ring('gJade', '#7fe0c4', '#2bb59a', '#0f5a4c')
        + R(12, (a) => `<circle cx="50" cy="13" r="1.6" fill="#d8fff2" opacity=".85" transform="rotate(${a} 50 50)"/>`)
        + `<circle cx="50" cy="88" r="8" fill="url(#gJade)" stroke="#0b1418" stroke-opacity=".5" stroke-width="1.2"/><circle cx="50" cy="88" r="3" fill="#0f5a4c"/><circle cx="47.5" cy="85.5" r="1.4" fill="#fff" opacity=".6"/>`
        + `<path d="M50 80 L50 76" stroke="#e8c26a" stroke-width="2"/>`,

    // Fuego: aro rojo-naranja con tres llamas grandes arriba y brasas
    fuego: ring('gFuego', '#ffd34d', '#f97316', '#b4231a')
        + `<path d="M50 2 C57 12 61 14 58 21 C56 25 44 25 42 21 C39 14 44 11 50 2Z" fill="#f97316"/><path d="M50 9 C54 15 55 17 53.5 20 C52 22.5 48 22.5 46.5 20 C45 17 47 14 50 9Z" fill="#ffd34d"/>`
        + `<g transform="rotate(-38 50 50)"><path d="M50 6 C55 13 57 15 55 20 C53.5 23 46.5 23 45 20 C43 15 46 12 50 6Z" fill="#ef5a1c"/><path d="M50 12 C52.5 16 53 17.5 52 19.5 C51 21 49 21 48 19.5 C47 17.5 48 15.5 50 12Z" fill="#ffc23d"/></g>`
        + `<g transform="rotate(38 50 50)"><path d="M50 6 C55 13 57 15 55 20 C53.5 23 46.5 23 45 20 C43 15 46 12 50 6Z" fill="#ef5a1c"/><path d="M50 12 C52.5 16 53 17.5 52 19.5 C51 21 49 21 48 19.5 C47 17.5 48 15.5 50 12Z" fill="#ffc23d"/></g>`
        + R(7, (a) => `<circle cx="50" cy="91" r="${1 + (a % 2)}" fill="#ffb02e" opacity=".85" transform="rotate(${a / 3 - 25} 50 50)"/>`),

    // Chimalli: escudo azul con tachuelas doradas y fleco de plumas abajo
    chimalli: `<g>`
        + R(9, (a, i) => `<path d="M50 84 C47 90 47 96 50 99 C53 96 53 90 50 84Z" fill="${i % 2 ? '#2bb59a' : '#5aa9cc'}" transform="rotate(${(i - 4) * 11} 50 50)"/>`)
        + `</g>` + ring('gChim', '#9fd6ee', '#3f8db5', '#1d4f6e', 37, 8)
        + R(8, (a) => `<circle cx="50" cy="13" r="2" fill="#f2c14e" stroke="#7a5a12" stroke-width=".6" transform="rotate(${a + 22.5} 50 50)"/>`)
        + `<path d="M44 9 L50 3 L56 9 L50 15Z" fill="#f2c14e" stroke="#7a5a12" stroke-width=".8"/>`,

    // Cempasúchil: aro oscuro con flores de cempasúchil agrupadas y pétalos sueltos
    cempasuchil: ring('gCemp', '#6b4a30', '#4e3421', '#2e1e12', 37, 5)
        + [[76, 22, 1.25], [84, 34, .8], [22, 76, 1.3], [32, 86, .9], [14, 62, .7]].map(([x, y, s]) =>
            `<g transform="translate(${x} ${y}) scale(${s})">` + R(12, (a) => `<ellipse cx="0" cy="-5" rx="2.6" ry="4.2" fill="#f2a516" stroke="#b86d0a" stroke-width=".5" transform="rotate(${a})"/>`)
            + R(8, (a) => `<ellipse cx="0" cy="-2.8" rx="1.8" ry="2.6" fill="#ffc94a" transform="rotate(${a + 22})"/>`) + `<circle r="1.8" fill="#d97a06"/></g>`).join('')
        + [[62, 8, 20], [90, 52, 70], [44, 94, 200], [10, 44, -60]].map(([x, y, a]) => `<ellipse cx="${x}" cy="${y}" rx="2" ry="3.4" fill="#f7b733" transform="rotate(${a} ${x} ${y})"/>`).join(''),

    // Navidad: corona de pino con esferas y moño
    navidad: R(28, (a, i) => `<ellipse cx="50" cy="12.5" rx="2.6" ry="5.2" fill="${i % 2 ? '#1f7a3d' : '#2e9e52'}" transform="rotate(${a} 50 50) rotate(${i % 2 ? 25 : -25} 50 12.5)"/>`)
        + R(28, (a, i) => `<ellipse cx="50" cy="12.5" rx="1.6" ry="3.4" fill="#4fc06e" opacity=".55" transform="rotate(${a + 6} 50 50)"/>`)
        + [[20, '#e63946'], [62, '#f2c14e'], [118, '#e63946'], [160, '#4cc9f0'], [205, '#f2c14e'], [250, '#e63946'], [300, '#4cc9f0'], [338, '#f2c14e']].map(([a, c]) => `<g transform="rotate(${a} 50 50)"><circle cx="50" cy="12" r="2.8" fill="${c}"/><circle cx="49" cy="11" r=".9" fill="#fff" opacity=".8"/></g>`).join('')
        + `<path d="M50 88 L40 82 L40 94Z M50 88 L60 82 L60 94Z" fill="#e63946" stroke="#8d1b25" stroke-width=".8"/><circle cx="50" cy="88" r="2.6" fill="#c1121f"/><path d="M48 90 L44 99 M52 90 L56 99" stroke="#e63946" stroke-width="2.2" stroke-linecap="round"/>`,

    // Corazón (Support): aro rosa dorado con alas a los lados y corazón-gema arriba
    corazon: `<g fill="#ffd1dc" stroke="#e0607e" stroke-width=".7">`
        + `<path d="M14 50 C4 44 2 36 4 30 C9 36 12 38 17 40 C9 34 8 28 9 22 C14 30 18 33 22 35Z"/>`
        + `<path d="M86 50 C96 44 98 36 96 30 C91 36 88 38 83 40 C91 34 92 28 91 22 C86 30 82 33 78 35Z"/></g>`
        + ring('gCor', '#ffc2d1', '#e0607e', '#9c2f4b')
        + `<path d="M50 20 C50 20 41 14 41 8.5 A4.6 4.6 0 0 1 50 6.8 A4.6 4.6 0 0 1 59 8.5 C59 14 50 20 50 20Z" fill="#ff4f7a" stroke="#fff8" stroke-width=".8"/><circle cx="46" cy="8.5" r="1.4" fill="#fff" opacity=".75"/>`
        + gem(50, 89, .9, '#ff8fab', '#fff'),

    // Tonatiuh (Plus): aro de oro con corona de rayos de sol arriba, laureles y gema abajo
    tonatiuh: R(13, (a, i) => `<path d="M50 ${i % 2 ? 6 : 1} L52.6 14 L47.4 14Z" fill="${i % 2 ? '#ffd76a' : '#f2a516'}" transform="rotate(${(i - 6) * 9} 50 50)"/>`)
        + `<circle cx="50" cy="11" r="5" fill="#ffd76a" stroke="#b8862a" stroke-width="1"/><circle cx="50" cy="11" r="2.2" fill="#ff9f1c"/>`
        + ring('gTona', '#fff1b3', '#f2c14e', '#a8741c', 37, 8)
        + R(5, (a, i) => leaf(29 - i * 1.5, 74 + i * 3.6, 100 + i * 14, 1, '#f2c14e', '#8a5f14')) + R(5, (a, i) => leaf(71 + i * 1.5, 74 + i * 3.6, 80 - i * 14, 1, '#f2c14e', '#8a5f14'))
        + gem(50, 89, 1.1, '#2bb59a', '#bff5e6'),
}

/** Marcos que existen (mismo orden que FrameService.ORDER en el back) */
export const FRAME_IDS = ['none', 'jade', 'fuego', 'chimalli', 'cempasuchil', 'navidad', 'corazon', 'tonatiuh']

let seq = 0
/** Sufijo único por avatar (lo pide cada UserAvatar una vez). */
export function frameUid() {
    seq += 1
    return `a${seq}`
}

/**
 * SVG interno del marco, o '' si no tiene dibujo (sin marco / desconocido).
 * uid hace únicos los id de los degradados: con varios avatares en la página, un id repetido dentro
 * de un elemento oculto (display:none) deja sin color a los demás.
 */
export function frameArt(id, uid = '') {
    const art = ART[id] || ''
    return uid ? art.replace(/(id="|url\(#)(g[A-Z]\w*)/g, `$1$2-${uid}`) : art
}
