// src/data/app/pendingCourse.js
// Curso elegido en la portada. Con sesión se aplica al momento; sin sesión, al terminar el registro o el inicio
// de sesión: el selector de idioma lo toma y entra directo a ese curso (sin pedir que se elija otra vez).
// Vive en sessionStorage 30 minutos: si se cierra el modal sin entrar, no se queda para siempre.
const KEY = 'tl-curso-pendiente'
const TTL_MS = 30 * 60 * 1000

function read() {
    try {
        const v = JSON.parse(sessionStorage.getItem(KEY) || 'null')
        if (!v?.code || Date.now() - v.at > TTL_MS) return null
        return v.code
    } catch {
        return null
    }
}

export function setPendingCourse(code) {
    try { sessionStorage.setItem(KEY, JSON.stringify({ code: String(code).toLowerCase(), at: Date.now() })) } catch { /* sin almacenamiento */ }
}

export const hasPendingCourse = () => !!read()

/** Lo devuelve y lo borra (se usa una sola vez). */
export function takePendingCourse() {
    const code = read()
    try { sessionStorage.removeItem(KEY) } catch { /* sin almacenamiento */ }
    return code
}
