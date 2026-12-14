// src/data/tianquiz/energyTiming.js
// Cuándo sube la energía: +1 cada 20 minutos (mismas reglas que EnergyService). El servidor manda cuántos
// segundos faltaban para el siguiente punto (nextPointSeconds) y aquí se descuenta lo que pasó desde entonces.

export const RECOVERY_MIN = 20

/** "12:40" (min:seg) */
function clock(ms) {
    const s = Math.max(0, Math.ceil(ms / 1000))
    return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`
}

/** "4 h 20 min" · "35 min" */
function span(ms) {
    const m = Math.max(1, Math.ceil(ms / 60000))
    const h = Math.floor(m / 60)
    if (!h) return `${m} min`
    return m % 60 ? `${h} h ${m % 60} min` : `${h} h`
}

/**
 * @param energy   { currentEnergy, maxEnergy, nextPointSeconds } (store de energía)
 * @param syncedAt cuándo respondió el servidor (ms)
 * @returns { nextIn: "12:40", fullIn: "4 h", full: boolean }
 */
export function energyTiming(energy, now = Date.now(), syncedAt = now) {
    const max = energy?.maxEnergy ?? 15
    const cur = energy?.currentEnergy ?? max
    if (energy?.unlimited || cur >= max) return { nextIn: '', fullIn: '', full: true }
    // Support: menos minutos por punto (los manda el servidor)
    const RECOVERY_MS = (Number(energy?.recoveryMinutes) > 0 ? energy.recoveryMinutes : RECOVERY_MIN) * 60 * 1000
    const first = Number(energy?.nextPointSeconds) > 0 ? energy.nextPointSeconds * 1000 : RECOVERY_MS
    const passed = Math.max(0, now - (syncedAt || now))
    // Si ya pasó el primero, los siguientes llegan cada 20 min
    const toNext = passed < first ? first - passed : RECOVERY_MS - ((passed - first) % RECOVERY_MS)
    return { nextIn: clock(toNext), fullIn: span(toNext + (max - cur - 1) * RECOVERY_MS), full: false }
}
