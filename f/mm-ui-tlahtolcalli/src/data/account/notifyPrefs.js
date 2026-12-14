// src/data/account/notifyPrefs.js
// Hora del recordatorio (Ajustes → Notificaciones): de 7 a 21 h, hora local del dispositivo (ReminderJob en el back).

export const HOURS = Array.from({ length: 15 }, (_, i) => i + 7)   // 7 … 21

/** 7 → "7 a. m." · 12 → "12 p. m." · 20 → "8 p. m." */
export function hourLabel(h) {
    const n = Number(h)
    if (!Number.isInteger(n)) return ''
    const twelve = n % 12 === 0 ? 12 : n % 12
    return `${twelve} ${n < 12 ? 'a. m.' : 'p. m.'}`
}
