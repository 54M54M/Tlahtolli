// Apoyo voluntario (Ko-fi). Cuando haya enlace, solo se cambia esta línea; mientras esté vacío, la tarjeta no se muestra.
// Los planes Support y Plus (src/components/tianquiz/SupportPlans.vue) se activan con el webhook de Ko-fi.
export const KOFI_URL = 'https://ko-fi.com/tlahtolcalli'

/** ¿Se muestra la tarjeta «Apoya el proyecto»? */
export const hasSupport = () => /^https:\/\/(www\.)?ko-fi\.com\/\S+$/.test(KOFI_URL)
