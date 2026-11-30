// Aleatorio con semilla: las pruebas que barajan dan siempre el mismo resultado
export function seeded(seed = 42) {
    let s = seed >>> 0
    return () => {
        s = (s * 1664525 + 1013904223) >>> 0
        return s / 2 ** 32
    }
}
