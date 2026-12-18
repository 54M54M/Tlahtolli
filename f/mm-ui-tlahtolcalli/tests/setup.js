// Node 25+ trae su propio localStorage (experimental) y, sin --localstorage-file, queda vacío (undefined) y tapa
// el de jsdom. Si no sirve, se pone uno en memoria para las pruebas. Va antes de importar código de la app.
function memoryStorage() {
    let data = new Map()
    return {
        get length() { return data.size },
        key: (i) => [...data.keys()][i] ?? null,
        getItem: (k) => (data.has(String(k)) ? data.get(String(k)) : null),
        setItem: (k, v) => { data.set(String(k), String(v)) },
        removeItem: (k) => { data.delete(String(k)) },
        clear: () => { data = new Map() },
    }
}
for (const name of ['localStorage', 'sessionStorage']) {
    let ok = false
    try { ok = typeof globalThis[name]?.clear === 'function' } catch { ok = false }
    if (!ok) Object.defineProperty(globalThis, name, { value: memoryStorage(), configurable: true, writable: true })
}

// Componentes con $t: el idioma (español por defecto) se instala en cada montaje
const { config } = await import('@vue/test-utils')
const { i18n } = await import('@/i18n/index.js')

config.global.plugins.push(i18n)
