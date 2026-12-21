// Web Push. Lo carga el service worker de Workbox (vite.config.js → importScripts).
// · Recordatorio diario: llega sin contenido y el texto vive aquí.
// · Seguidores («hernan empezó a seguirte», «hernan quiere seguirte»): llega con título, texto, tag y url
//   (cifrados por el servidor; el navegador los descifra antes de este evento).
// Hasta 3 al día (9, 15 y 20 h): texto y conejo cambian con la hora local del teléfono.
// Mañana: conejo con lupa (curioso) · tarde: cualquiera · noche: con megáfono (último aviso).
const BUNNIES = {
    lupa: ['/notif/lupa-1.png', '/notif/lupa-2.png'],
    megafono: ['/notif/megafono-1.png', '/notif/megafono-2.png'],
}
const pick = (list) => list[Math.floor(Math.random() * list.length)]

// Idioma de la app (lo manda la app con 'tl:lang'; se guarda en Cache Storage para cuando la app está cerrada)
const LANG_CACHE = 'tl-prefs'
const LANG_URL = '/__tl-lang'
self.addEventListener('message', (event) => {
    const d = event.data
    if (!d || d.type !== 'tl:lang' || !['es', 'en', 'pt'].includes(d.lang)) return
    event.waitUntil(caches.open(LANG_CACHE).then((c) => c.put(LANG_URL, new Response(d.lang))).catch(() => {}))
})
async function appLang() {
    try {
        const r = await (await caches.open(LANG_CACHE)).match(LANG_URL)
        return r ? await r.text() : 'es'
    } catch {
        return 'es'
    }
}

function reminder(hour = new Date().getHours(), lang = 'es') {
    if (lang === 'en') {
        if (hour < 12) return { body: 'Shall we start the day with a lesson? It only takes a few minutes.', icon: pick(BUNNIES.lupa) }
        if (hour < 18) return { body: 'A quick lesson and your streak stays alive.', icon: pick([...BUNNIES.lupa, ...BUNNIES.megafono]) }
        return { body: "Last reminder today: do a lesson before your streak goes out.", icon: pick(BUNNIES.megafono) }
    }
    if (lang === 'pt') {
        if (hour < 12) return { body: 'Vamos começar o dia com uma lição? Leva só alguns minutos.', icon: pick(BUNNIES.lupa) }
        if (hour < 18) return { body: 'Uma lição rápida e sua sequência continua viva.', icon: pick([...BUNNIES.lupa, ...BUNNIES.megafono]) }
        return { body: 'Último lembrete de hoje: faça uma lição antes que sua sequência se apague.', icon: pick(BUNNIES.megafono) }
    }
    if (hour < 12) return { body: '¿Empezamos el día con una lección? Son solo unos minutos.', icon: pick(BUNNIES.lupa) }
    if (hour < 18) return { body: 'Una lección rápida y tu racha sigue viva.', icon: pick([...BUNNIES.lupa, ...BUNNIES.megafono]) }
    return { body: 'Último aviso de hoy: haz una lección antes de que se apague tu racha.', icon: pick(BUNNIES.megafono) }
}

// Contenido del aviso, si trae (JSON); si no, es el recordatorio
function payload(event) {
    try {
        const d = event.data && event.data.json()
        return d && d.body ? d : null
    } catch {
        return null
    }
}

self.addEventListener('push', (event) => {
    const msg = payload(event)
    if (msg) {
        event.waitUntil(self.registration.showNotification(msg.title || 'Tlahtolcalli', {
            body: msg.body,
            icon: pick(BUNNIES.lupa),
            badge: '/favicon-96x96.png',
            tag: msg.tag || 'seguidores',   // uno nuevo del mismo tipo reemplaza al anterior
            renotify: true,
            data: { url: msg.url || '/app' },
        }))
        return
    }
    // De paso busca versión nueva de la app: si la hay, se descarga ahora y, como la app está cerrada,
    // queda instalada sin esperar al aviso de «Nueva versión». Si falla no pasa nada.
    const update = self.registration.update().catch(() => {})
    event.waitUntil(Promise.all([update, appLang().then((lang) => {
        const { body, icon } = reminder(new Date().getHours(), lang)
        return self.registration.showNotification('Tlahtolcalli', {
            body,
            icon,                                  // imagen grande de la notificación (a la derecha en Android)
            badge: '/favicon-96x96.png',
            tag: 'recordatorio',   // uno nuevo reemplaza al anterior
            renotify: true,       // el de la tarde también suena aunque siga el de la mañana
            data: { url: '/app' },
        })
    })]))
})

// Al tocarla: enfoca la app si ya está abierta; si no, la abre en /app
self.addEventListener('notificationclick', (event) => {
    event.notification.close()
    const url = (event.notification.data && event.notification.data.url) || '/app'
    event.waitUntil((async () => {
        const wins = await self.clients.matchAll({ type: 'window', includeUncontrolled: true })
        for (const w of wins) {
            if (new URL(w.url).origin === self.location.origin && 'focus' in w) {
                await w.focus()
                // Sin navegar a la fuerza (puede estar a media lección): la app decide (main.js, 'tl:open')
                if (url !== '/app') w.postMessage({ type: 'tl:open', url })
                return
            }
        }
        await self.clients.openWindow(url)
    })())
})
