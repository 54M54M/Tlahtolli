<template>
  <!-- Sitio en mantenimiento (estado en src/offline/status.js): la base no responde o el back está fuera de servicio.
       Misma presentación que la página 404. Tapa todo, también la pantalla de "Sin conexión". -->
  <main v-if="maintenance" role="alertdialog" aria-labelledby="mant-title"
        class="fixed inset-0 z-[160] overflow-y-auto bg-surface-3 text-gray-100 font-sans select-text px-6 py-12
               flex items-center justify-center">
    <div class="max-w-4xl w-full flex flex-col md:flex-row items-center gap-8 md:gap-14">
      <img :src="image" alt="" width="347" height="361" class="w-44 md:w-64 shrink-0 select-none" draggable="false">
      <div class="text-center md:text-left">
        <p class="text-sm font-semibold tracking-widest text-turquesa uppercase mb-3">{{ $t('MaintenanceScreen.enMantenimiento') }}</p>
        <h1 id="mant-title" class="text-4xl md:text-5xl font-bold mb-4">{{ $t('MaintenanceScreen.volvemosPronto') }}</h1>
        <p class="text-gray-300 text-lg leading-relaxed mb-3">{{ $t('MaintenanceScreen.fueraDeServicio') }}</p>
        <p class="text-gray-300 text-lg leading-relaxed mb-8">
          {{ $t('MaintenanceScreen.siguenosEn') }} <a :href="X_URL" target="_blank" rel="noopener me" class="lnk">{{ $t('MaintenanceScreen.xTwitter') }}</a>
          {{ $t('MaintenanceScreen.y') }} <a :href="FB_URL" target="_blank" rel="noopener me" class="lnk">{{ $t('MaintenanceScreen.facebook') }}</a>
          {{ $t('MaintenanceScreen.paraConocerLasNovedades') }}
        </p>
        <div class="flex flex-col sm:flex-row gap-3 justify-center md:justify-start">
          <button @click="retry"
                  class="px-6 py-3 rounded-xl bg-turquesa-deep hover:bg-turquesa-deeper font-semibold text-center">
            {{ $t('MaintenanceScreen.reintentar') }}
          </button>
        </div>
      </div>
    </div>
  </main>
</template>

<script setup>
import { maintenance } from '../../offline/status.js'
import { toch, TOCH_BIENVENIDA } from '../../data/app/toch.js'

const X_URL = 'https://x.com/tlahtolcalli'
const FB_URL = 'https://www.facebook.com/people/Tlahtolcalli/61597240434791/'
const image = toch(TOCH_BIENVENIDA)   // Toch con megáfono

// Recargar: si el servicio volvió, la app carga normal; si no, la pantalla vuelve a salir
const retry = () => window.location.reload()
</script>

<style scoped>
.lnk { color: rgb(var(--turquesa)); font-weight: 600; }
.lnk:hover { text-decoration: underline; }
</style>
