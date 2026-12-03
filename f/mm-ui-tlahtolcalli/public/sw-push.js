// Recordatorio diario (Web Push). Lo carga el service worker de Workbox (vite.config.js → importScripts).
// El servidor manda el aviso sin contenido: el texto vive aquí.
// Hasta 3 al día (9, 15 y 20 h): texto y conejo cambian con la hora local del teléfono.
// Mañana: conejo con lupa (curioso) · tarde: cualquiera · noche: con megáfono (último aviso).
const BUNNIES = {
    lupa: ['/notif/lupa-1.png', '/notif/lupa-2.png'],
    megafono: ['/notif/megafono-1.png', '/notif/megafono-2.png'],
}
const pick = (list) => list[Math.floor(Math.random() * list.length)]

function reminder(hour = new Date().getHours()) {
    if (hour < 12) return { body: '¿Empezamos el día con una lección? Son solo unos minutos.', icon: pick(BUNNIES.lupa) }
    if (hour < 18) return { body: 'Una lección rápida y tu racha sigue viva.', icon: pick([...BUNNIES.lupa, ...BUNNIES.megafono]) }
    return { body: 'Último aviso de hoy: haz una lección antes de que se apague tu racha.', icon: pick(BUNNIES.megafono) }
}

self.addEventListener('push', (event) => {
    const { body, icon } = reminder()
    // De paso busca versión nueva de la app: si la hay, se descarga ahora y, como la app está cerrada,
    // queda instalada sin esperar al aviso de «Nueva versión». Si falla no pasa nada.
    const update = self.registration.update().catch(() => {})
    event.waitUntil(Promise.all([update, self.registration.showNotification('Tlahtolcalli', {
        body,
        icon,                                  // imagen grande de la notificación (a la derecha en Android)
        badge: '/favicon-96x96.png',
        tag: 'recordatorio',   // uno nuevo reemplaza al anterior
        renotify: true,       // el de la tarde también suena aunque siga el de la mañana
        data: { url: '/app' },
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
                await w.focus()   // sin navegar: puede estar a media lección
                return
            }
        }
        await self.clients.openWindow(url)
    })())
})
