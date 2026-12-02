// Recordatorio diario (Web Push). Lo carga el service worker de Workbox (vite.config.js → importScripts).
// El servidor manda el aviso sin contenido: el texto vive aquí.
self.addEventListener('push', (event) => {
    event.waitUntil(self.registration.showNotification('Tlahtolcalli', {
        body: '¿Una lección rápida? Tu racha te espera.',
        icon: '/android-chrome-192x192.png',
        badge: '/favicon-96x96.png',
        tag: 'recordatorio',   // uno nuevo reemplaza al anterior
        renotify: false,
        data: { url: '/app' },
    }))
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
