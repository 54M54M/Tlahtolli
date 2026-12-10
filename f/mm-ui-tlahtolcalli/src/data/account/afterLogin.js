// Destino después de entrar: si alguien abre el perfil de otra persona (/app/u/usuario) sin sesión,
// se recuerda y, al terminar de entrar o registrarse (y elegir idioma), la app lo lleva ahí.
const KEY = 'tl:after-login'
const ALLOWED = /^\/app\/u\/[^/?#]{1,60}$/

export function rememberDestination(path) {
    try { if (ALLOWED.test(path)) sessionStorage.setItem(KEY, path) } catch { /* sin almacenamiento */ }
}

/** El destino guardado (y lo borra), o null. */
export function takeDestination() {
    try {
        const p = sessionStorage.getItem(KEY)
        sessionStorage.removeItem(KEY)
        return p && ALLOWED.test(p) ? p : null
    } catch {
        return null
    }
}

export function hasDestination() {
    try { return !!sessionStorage.getItem(KEY) } catch { return false }
}
