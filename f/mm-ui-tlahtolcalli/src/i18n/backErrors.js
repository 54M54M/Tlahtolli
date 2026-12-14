// Mensajes de error del back (siempre en español) → inglés cuando la app está en inglés.
// Los que no estén aquí se muestran tal cual.
import { lang } from './index.js'

const EN = {
    'Activa el recordatorio en este dispositivo': 'Turn on the reminder on this device',
    'Debes quedarte con al menos un idioma.': 'You must keep at least one language.',
    'El enlace está incompleto': 'The link is incomplete',
    'El enlace no es válido o ya se usó': 'The link is not valid or was already used',
    'El enlace no es válido o ya se usó. Pide uno nuevo': 'The link is not valid or was already used. Ask for a new one',
    'El enlace venció. Pide uno nuevo': 'The link expired. Ask for a new one',
    'El inicio con Google no está disponible': 'Signing in with Google is not available',
    'Elige una hora entre las 7 y las 21': 'Choose a time between 7 and 21',
    'Enlace inválido': 'Invalid link',
    'Es tu idioma actual. Cambia de idioma para poder quitarlo.': 'It is your current language. Switch languages to remove it.',
    'Esa invitación ya no existe': 'That invitation no longer exists',
    'Esa novedad ya no existe': 'That update no longer exists',
    'Escribe tu nombre (máximo 100 caracteres)': 'Write your name (100 characters max)',
    'Escribe tu nombre de usuario exactamente para confirmar': 'Type your username exactly to confirm',
    'Escribe tu usuario o tu correo': 'Write your username or your email',
    'Escribe un correo válido': 'Write a valid email',
    'Ese artículo no existe': 'That item does not exist',
    'Ese correo ya lo usa otra cuenta': 'Another account already uses that email',
    'Ese idioma no está en tus cursos': 'That language is not in your courses',
    'Ese usuario ya está en uso. Si es tuyo, inicia sesión o recupera tu contraseña.': 'That username is taken. If it is yours, sign in or recover your password.',
    'Ese usuario ya está ocupado': 'That username is taken',
    'Ese ya es tu correo': 'That is already your email',
    'Espera un minuto antes de pedir otro correo': 'Wait a minute before asking for another email',
    'Esta lección todavía está bloqueada': 'This lesson is still locked',
    'Este enlace corresponde a un cambio de correo anterior': 'This link belongs to an earlier email change',
    'Este enlace corresponde a un correo anterior': 'This link belongs to an earlier email',
    'Este enlace corresponde a un correo anterior. Pide uno nuevo': 'This link belongs to an earlier email. Ask for a new one',
    'Este nivel todavía está bloqueado': 'This level is still locked',
    'Inicia sesión': 'Sign in',
    'La contraseña actual no es correcta': 'The current password is not correct',
    'La contraseña debe tener al menos 8 caracteres': 'The password must have at least 8 characters',
    'La contraseña no es correcta': 'The password is not correct',
    'La cuenta no existe': 'The account does not exist',
    'La nueva contraseña debe ser distinta a la actual': 'The new password must be different from the current one',
    'La nueva contraseña debe tener al menos 8 caracteres': 'The new password must have at least 8 characters',
    'La sesión de Google venció, intenta de nuevo': 'The Google session expired, try again',
    'Los recordatorios no están disponibles': 'Reminders are not available',
    'Marca un motivo o escribe un comentario': 'Pick a reason or write a comment',
    'Mensaje demasiado largo': 'Message too long',
    'No puedes bloquearte a ti mismo': 'You cannot block yourself',
    'No puedes chocarte la mano a ti mismo': 'You cannot high-five yourself',
    'No puedes seguirte a ti mismo': 'You cannot follow yourself',
    'No se pudo enviar el correo': 'The email could not be sent',
    'No se pudo validar tu cuenta de Google': 'Your Google account could not be verified',
    'No te alcanzan los tomīn': 'You do not have enough tomīn',
    'Pediste demasiados correos. Intenta de nuevo en una hora': 'You asked for too many emails. Try again in an hour',
    'Perfil privado': 'Private profile',
    'Solo entre amigos que se siguen': 'Only between friends who follow each other',
    'Solo puedes acceder a tus propios datos': 'You can only access your own data',
    'Solo puedes invitar a amigos que se siguen entre sí': 'You can only invite friends who follow each other',
    'Suscripción inválida': 'Invalid subscription',
    'Tu correo ya está verificado': 'Your email is already verified',
    'Tu cuenta de Google no tiene el correo verificado': 'Your Google account does not have a verified email',
    'Tu energía ya está llena': 'Your energy is already full',
    'Una cuenta de administrador no se puede borrar desde la app': 'An administrator account cannot be deleted from the app',
    'Usuario no encontrado': 'User not found',
    'Usuario: de 3 a 30 caracteres (letras, números, punto o guion bajo)': 'Username: 3 to 30 characters (letters, numbers, dot or underscore)',
    'Ya hay una cuenta con ese correo. Si es tuya, inicia sesión o recupera tu contraseña.': 'There is already an account with that email. If it is yours, sign in or recover your password.',
    'Ya hiciste los repasos rápidos de hoy. Vuelve mañana': 'You already did today\'s quick reviews. Come back tomorrow',
    'credenciales incorrectas': 'wrong username or password',
    'mínimo 8 caracteres': 'at least 8 characters',
    'usa de 3 a 30 caracteres: letras, números, punto o guion bajo': 'use 3 to 30 characters: letters, numbers, dot or underscore',
}
// Mensajes que empiezan igual y traen un dato al final
const PREFIX = [
    ['Ya hay una cuenta con este correo. Inicia sesión con tu usuario y contraseña ', 'There is already an account with this email. Sign in with your username and password '],
    ['Podrás cambiar tu usuario de nuevo el ', 'You can change your username again on '],
]

/** Traduce un mensaje del back si la app está en inglés (los de validación vienen como «campo: mensaje, …»). */
export function backError(message) {
    if (lang() === 'es' || typeof message !== 'string') return message
    if (EN[message]) return EN[message]
    for (const [es, en] of PREFIX) if (message.startsWith(es)) return en + message.slice(es.length)
    return message.split(', ').map((part) => {
        const i = part.indexOf(': ')
        if (i < 0) return EN[part] ?? part
        const msg = part.slice(i + 2)
        return part.slice(0, i + 2) + (EN[msg] ?? msg)
    }).join(', ')
}
