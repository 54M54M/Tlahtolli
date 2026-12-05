// Usuario sin espacios: es un nombre, no una frase. Se quitan mientras se escribe o se pega.
export const noSpaces = (v) => String(v ?? '').replace(/\s+/g, '')

// Atributos para los campos de usuario: sin espacios, sin mayúscula automática ni corrector
export const USERNAME_INPUT = { maxlength: 30, autocapitalize: 'none', autocorrect: 'off', spellcheck: 'false' }
