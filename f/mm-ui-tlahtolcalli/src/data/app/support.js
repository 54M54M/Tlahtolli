// Apoyo voluntario (Ko-fi). Cuando haya enlace, solo se cambia esta línea; mientras esté vacío, la tarjeta no se muestra.
// No da tomīn ni ventajas en la app.
export const KOFI_URL = 'https://ko-fi.com/tlahtolcalli'

/** ¿Se muestra la tarjeta «Apoya el proyecto»? */
export const hasSupport = () => /^https:\/\/(www\.)?ko-fi\.com\/\S+$/.test(KOFI_URL)
