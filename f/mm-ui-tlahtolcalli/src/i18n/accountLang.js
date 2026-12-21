// Idioma de la app ↔ cuenta (ta_users.ui_lang).
//  · Al iniciar sesión: si en este dispositivo se eligió un idioma (en el login o en Preferencias), se guarda en la cuenta;
//    si no, se usa el de la cuenta (y la app se recarga en ese idioma).
//  · Al cambiarlo en Preferencias: se guarda en la cuenta y se recarga.
//  · El service worker lo guarda para escribir el recordatorio diario en ese idioma (public/sw-push.js).
import { accountApi } from '../api/apiClient.js'
import { LANGS, lang, langChosenHere, setLang } from './index.js'

/** Avisa al service worker del idioma (para el texto del recordatorio). */
export function tellServiceWorker(l = lang()) {
    try {
        navigator.serviceWorker?.ready?.then((reg) => reg.active?.postMessage({ type: 'tl:lang', lang: l })).catch(() => {})
    } catch { /* sin service worker */ }
}

/** Después de iniciar sesión o al abrir la app con sesión: user = respuesta del back (trae uiLang). */
export async function syncAccountLang(user) {
    if (!user) return
    const account = LANGS.includes(user.uiLang) ? user.uiLang : 'es'
    if (langChosenHere()) {
        if (account !== lang()) await accountApi.setLang(lang()).catch(() => {})
        return
    }
    if (account !== lang()) setLang(account, { explicit: false })
}

/** Cambiar desde Preferencias (con sesión): guarda en la cuenta y recarga. */
export async function changeLang(l, { signedIn = false } = {}) {
    if (signedIn) await accountApi.setLang(l).catch(() => {})
    tellServiceWorker(l)
    setLang(l)
}
