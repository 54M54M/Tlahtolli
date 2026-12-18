<template>
  <!-- Titulo views -->
  <header v-if="variant === 'simple'"
          class="pt-3 pb-2 md:pb-3 px-4 text-white w-full fixed top-0 left-0 md:left-[-70px] right-20 z-20 bg-surface-0">
    <div class="md:max-w-xl mx-auto flex justify-center items-center relative min-h-[28px]">  <!-- alto fijo: sin título la flecha no se sube -->
      <!-- Botón de regreso opcional (p. ej. Editar perfil → Perfil) -->
      <router-link v-if="showBack" :to="backRoute" custom v-slot="{ href, navigate }">
        <a :href="href" :aria-label="$t('vHeader.volver')" @click="goBack($event, navigate)"
           class="absolute left-0 text-gray-400 hover:text-white transition-colors">
        <svg xmlns="http://www.w3.org/2000/svg" class="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7" />
        </svg>
        </a>
      </router-link>
      <h1 class="text-lg font-bold">{{ title }}</h1>
    </div>
  </header>

  <!-- HomeView header -->
  <!-- Se queda pegado arriba al hacer scroll (sticky dentro de #app) y se vuelve tarjeta para no perder
       idioma y energía. Mismo diseño que el encabezado de los niveles: tarjeta bg-surface-2 flotando, sin franja
       opaca detrás, así las cards pasan completas por debajo.
       El alto no cambia al pegarse (py-[7px] + borde de 1px = 8px): así nada brinca. -->
  <div v-else-if="variant === 'homeview'"
       class="sticky top-0 py-1 text-white w-full z-30">
    <!-- Tres columnas: los lados (1fr) miden lo mismo, así el título queda centrado aunque el botón de idioma
         y el de energía tengan anchos distintos; en pantallas angostas el título pasa a dos líneas en vez de empujar la energía -->
    <div class="md:max-w-xl md:mx-auto">
    <div class="grid grid-cols-[1fr_minmax(0,auto)_1fr] items-center gap-2 px-3 py-[7px] rounded-xl border transition-all duration-200"
         :class="stuck ? 'mx-0 bg-surface-2 border-line shadow-lg shadow-black/40' : '-mx-3 bg-transparent border-transparent'">
      <!-- Izquierda - Botón para cambiar idioma -->
      <div class="justify-self-start">
        <div class="flex items-center gap-2 px-3 py-1 rounded-full transition-all duration-300 hover:scale-105 cursor-pointer"
             :style="{ backgroundColor: currentLanguageData.colorSoft }" @click="openLanguageSelector">
          <div class="w-6 h-6 rounded-full flex items-center justify-center text-white text-xs font-bold"
               :style="{ backgroundColor: currentLanguageData.color }">
            {{ currentLanguageData.flag }}
          </div>
        </div>
      </div>

      <!-- Centro -->
      <div class="min-w-0 text-center">
        <!-- Pegado (tarjeta) el título baja un punto para no pasar a dos líneas en celulares angostos -->
        <h1 class="font-semibold leading-tight [text-wrap:balance] transition-[font-size] duration-200"
            :class="stuck ? 'text-sm min-[420px]:text-base md:text-lg' : 'text-base min-[420px]:text-lg md:text-xl'">{{ title }}</h1>
      </div>

      <!-- Derecha -->
      <div class="justify-self-end">
        <div class="flex items-center px-3 py-1 rounded-full transition-all duration-300 hover:scale-105 relative bg-cempasuchil/25"
             @click="openEnergy">
          <div class="h-6 rounded-full flex items-center justify-center text-white text-xs font-bold">
            <svg width="16px" height="16px" viewBox="0 0 32 32" enable-background="new 0 0 32 32"
                 version="1.1" xml:space="preserve" xmlns="http://www.w3.org/2000/svg"
                 xmlns:xlink="http://www.w3.org/1999/xlink">
                            <path
                                d="M26.8,11.5l-12,19C14.7,30.8,14.3,31,14,31c-0.1,0-0.2,0-0.3-0.1c-0.4-0.2-0.7-0.6-0.6-1.1L14.8,17H6    c-0.4,0-0.7-0.2-0.9-0.5c-0.2-0.3-0.1-0.7,0.1-1l10-14c0.3-0.4,0.7-0.5,1.1-0.4C16.7,1.2,17,1.6,17,2v8h9c0.4,0,0.7,0.2,0.9,0.5    C27,10.8,27,11.2,26.8,11.5z"
                                fill="#f2a516" />
                        </svg>
          </div>
          <span class="text-xs font-semibold ml-1" :style="{ color: '#f2a516' }">
                        {{ energyStore.energyLabel }}
                    </span>
        </div>
      </div>
    </div>
    </div>
  </div>

  <!-- Niveles views -->
  <!-- Flota sobre las unidades igual que el de Inicio: sin franja opaca, las cards pasan completas por debajo.
       El contenedor no recibe clics (pointer-events-none) para no tapar las cards en el margen de arriba. -->
  <div v-else-if="variant === 'levels'"
       :class="['text-white w-full fixed top-0 left-0 md:left-[-70px] right-0 z-30 pt-4 pl-4 pr-4 pb-0 pointer-events-none']">
    <div class="md:max-w-xl mx-auto bg-surface-2 rounded-xl px-4 py-3 border border-line shadow-lg shadow-black/40 pointer-events-auto">

      <div class="flex justify-between items-center">

        <router-link :to="backRoute"
                     class="text-white text-sm flex items-center gap-2 px-3 py-1 rounded-full transition-all duration-300 hover:scale-105">
                    <span class="font-bold">
                        <span :aria-label="$t('vHeader.volver2')">
                            <svg fill="#a3ada9" height="20px" width="20px" version="1.1" id="Capa_1"
                                 xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"
                                 viewBox="0 0 460.775 460.775" xml:space="preserve">
                                <g id="SVGRepo_iconCarrier">
                                    <path
                                        d="M285.08,230.397L456.218,59.27c6.076-6.077,6.076-15.911,0-21.986L423.511,4.565c-2.913-2.911-6.866-4.55-10.992-4.55 c-4.127,0-8.08,1.639-10.993,4.55l-171.138,171.14L59.25,4.565c-2.913-2.911-6.866-4.55-10.993-4.55 c-4.126,0-8.08,1.639-10.992,4.55L4.558,37.284c-6.077,6.075-6.077,15.909,0,21.986l171.138,171.128L4.575,401.505 c-6.074,6.077-6.074,15.911,0,21.986l32.709,32.719c2.911,2.911,6.865,4.55,10.992,4.55c4.127,0,8.08-1.639,10.994-4.55 l171.117-171.12l171.118,171.12c2.913,2.911,6.866,4.55,10.993,4.55c4.128,0,8.081-1.639,10.992-4.55l32.709-32.719 c6.074-6.075,6.074-15.909,0-21.986L285.08,230.397z">
                                    </path>
                                </g>
                            </svg>
                        </span>
                    </span>
        </router-link>

        <div class="text-center flex-1 max-w-[200px] md:max-w-[315px] mx-4">
          <h2 class="text-sm font-semibold truncate">{{ subtitle }}</h2>
          <h1 class="text-lg font-bold truncate">{{ title }}</h1>
        </div>

        <div>
          <!-- Desktop: Muestra badge de energía -->
          <div v-if="!isMobile"
               class="flex items-center px-3 py-1 mt-2 rounded-full transition-all duration-300 hover:scale-105 relative bg-cempasuchil/25"
               @click="openEnergy">
            <div class="h-6 rounded-full flex items-center justify-center text-white text-xs font-bold">
              <svg width="16px" height="16px" viewBox="0 0 32 32" enable-background="new 0 0 32 32"
                   version="1.1" xml:space="preserve" xmlns="http://www.w3.org/2000/svg"
                   xmlns:xlink="http://www.w3.org/1999/xlink">
                                <path
                                    d="M26.8,11.5l-12,19C14.7,30.8,14.3,31,14,31c-0.1,0-0.2,0-0.3-0.1c-0.4-0.2-0.7-0.6-0.6-1.1L14.8,17H6    c-0.4,0-0.7-0.2-0.9-0.5c-0.2-0.3-0.1-0.7,0.1-1l10-14c0.3-0.4,0.7-0.5,1.1-0.4C16.7,1.2,17,1.6,17,2v8h9c0.4,0,0.7,0.2,0.9,0.5    C27,10.8,27,11.2,26.8,11.5z"
                                    fill="#f2a516" />
                            </svg>
            </div>
            <span class="text-xs font-semibold ml-1" :style="{ color: '#f2a516' }">
                            {{ energyStore.energyLabel }}
                        </span>
          </div>

          <!-- Mobile: Muestra badge de lengua -->
          <div v-else
               class="flex items-center gap-2 px-3 py-1 rounded-full transition-all duration-300 hover:scale-105"
               :style="{
                            backgroundColor: currentLanguageData.colorSoft,
                            border: `2px solid ${currentLanguageData.color}`
                        }">
            <div class="w-6 h-6 rounded-full flex items-center justify-center text-white text-xs font-bold"
                 :style="{ backgroundColor: currentLanguageData.color }">
              {{ currentLanguageData.flag }}
            </div>
          </div>
        </div>

      </div>

    </div>
  </div>

  <!-- Ejercicios views -->
  <div v-else-if="variant === 'lesson'"
       :class="['py-3 px-4 text-white w-full fixed top-0 left-0 right-0 z-10 pt-2 pb-0']">
    <div class="bg-surface-2 rounded-xl px-4 pt-[5px] pb-5">
      <div class="max-w-xl mx-auto md:max-w-5xl">
        <div class="flex justify-between items-center mb-3 mt-2">

          <button @click="$emit('exit-lesson')"
                  class="text-white text-sm flex items-center gap-2 px-3 pt-2 rounded-full transition-all duration-300 hover:scale-105">
                        <span class="font-bold">
                            <span :aria-label="$t('vHeader.volver2')">
                                <svg fill="#a3ada9" height="20px" width="20px" version="1.1" id="Capa_1"
                                     xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"
                                     viewBox="0 0 460.775 460.775" xml:space="preserve">
                                    <g id="SVGRepo_iconCarrier">
                                        <path
                                            d="M285.08,230.397L456.218,59.27c6.076-6.077,6.076-15.911,0-21.986L423.511,4.565c-2.913-2.911-6.866-4.55-10.992-4.55 c-4.127,0-8.08,1.639-10.993,4.55l-171.138,171.14L59.25,4.565c-2.913-2.911-6.866-4.55-10.993-4.55 c-4.126,0-8.08,1.639-10.992,4.55L4.558,37.284c-6.077,6.075-6.077,15.909,0,21.986l171.138,171.128L4.575,401.505 c-6.074,6.077-6.074,15.911,0,21.986l32.709,32.719c2.911,2.911,6.865,4.55,10.992,4.55c4.127,0,8.08-1.639,10.994-4.55 l171.117-171.12l171.118,171.12c2.913,2.911,6.866,4.55,10.993,4.55c4.128,0,8.081-1.639,10.992-4.55l32.709-32.719 c6.074-6.075,6.074-15.909,0-21.986L285.08,230.397z">
                                        </path>
                                    </g>
                                </svg>
                            </span>
                        </span>
          </button>

          <div class="text-center -mt-3">
            <h2 class="text-xs tracking-wider font-semibold mb-[-5px] uppercase">
              {{ title }}
            </h2>
          </div>

          <!-- Nivel rápido: vidas en lugar de energía -->
          <div v-if="lives !== null" class="flex items-center gap-1 px-3 py-1 mt-2 rounded-full bg-grana/20"
               role="img" :aria-label="$t('vHeader.vidas0', [lives])">
            <Heart class="w-4 h-4 text-grana" fill="currentColor" aria-hidden="true" />
            <span class="text-xs font-semibold text-grana tabular-nums">{{ lives }}</span>
          </div>
          <div v-else class="flex items-center px-3 py-1 mt-2 rounded-full transition-all duration-300 hover:scale-105 relative bg-cempasuchil/25"
               @click="$emit('energy-click')">
            <div class="h-6 rounded-full flex items-center justify-center text-white text-xs font-bold">
              <svg width="16px" height="16px" viewBox="0 0 32 32" enable-background="new 0 0 32 32"
                   version="1.1" xml:space="preserve" xmlns="http://www.w3.org/2000/svg"
                   xmlns:xlink="http://www.w3.org/1999/xlink">
                                <path
                                    d="M26.8,11.5l-12,19C14.7,30.8,14.3,31,14,31c-0.1,0-0.2,0-0.3-0.1c-0.4-0.2-0.7-0.6-0.6-1.1L14.8,17H6    c-0.4,0-0.7-0.2-0.9-0.5c-0.2-0.3-0.1-0.7,0.1-1l10-14c0.3-0.4,0.7-0.5,1.1-0.4C16.7,1.2,17,1.6,17,2v8h9c0.4,0,0.7,0.2,0.9,0.5    C27,10.8,27,11.2,26.8,11.5z"
                                    fill="#f2a516" />
                            </svg>
            </div>
            <span class="text-xs font-semibold ml-1" :style="{ color: '#f2a516' }">
                            {{ energyStore.energyLabel }}
                        </span>

            <div v-if="energyStore.energyChanges.length > 0 && energyStore.currentEnergy < 15"
                 class="absolute -top-1 -left-1">
              <div v-for="change in energyStore.energyChanges" :key="change.id"
                   class="text-xs font-bold px-1 py-0.5 rounded-full slow-pulse"
                   :class="change.type === 'gain' ? 'text-cempasuchil bg-cempasuchil/5' : 'text-cempasuchil bg-cempasuchil/5'">
                {{ change.value > 0 ? '+' : '' }}{{ change.value }}
              </div>
            </div>
          </div>

        </div>

        <div class="flex justify-center w-full mt-[-15px]">
          <div class="w-7/12">
            <ProgressBar :current="progressCurrent" :total="progressTotal" />
          </div>
        </div>
      </div>

    </div>

  </div>

  <!-- Energía: cuánta hay y cómo recuperarla (solo fuera de las lecciones) -->
  <EnergySheet v-if="variant !== 'lesson'" v-model:open="energyOpen" />

  <!-- ── Modal de selección de idioma (Teleport → mismo árbol Vue/Pinia) ──── -->
  <Teleport to="body">
    <div v-if="showLanguageModal" class="fixed inset-0 z-[10000] flex items-center justify-center bg-black/70"
         @click.self="closeLanguageModal">
      <div class="w-[90%] max-w-[500px]">
        <VariantSelection :is-modal="true" @close="closeLanguageModal"
                          @language-selected="onLanguageSelected" />
      </div>
    </div>
  </Teleport>

</template>

<script>
import { token, languageColor } from '../../utils/palette.js';
import Badge from '../ui/Badge.vue';
import ProgressBar from '../ui/ProgressBar.vue';
import { useAuthStore } from '../../stores/auth';
import { useEnergyStore } from '../../stores/energy';
import VariantSelection from '../../views/home/VariantSelection.vue';
import EnergySheet from '../tianquiz/EnergySheet.vue';
import { Heart } from 'lucide-vue-next';
import { t as tr } from '../../i18n/index.js'

export default {
  name: 'Header',
  components: {
    Badge,
    ProgressBar,
    VariantSelection,
    EnergySheet,
    Heart,
  },
  setup() {
    const energyStore = useEnergyStore();
    return { energyStore };
  },
  props: {
    variant: {
      type: String,
      default: 'simple',
      validator: (value) => ['simple', 'levels', 'lesson', 'homeview'].includes(value)
    },
    title: {
      type: String,
      required: true
    },
    subtitle: {
      type: String,
      default: ''
    },
    backRoute: {
      type: [String, Object],
      default: '/app'
    },
    /** Solo en variant 'simple': muestra la flecha para volver a backRoute. */
    showBack: {
      type: Boolean,
      default: false
    },
    /** Con showBack: regresa en el historial (un solo paso) si se llegó desde la app; si no, va a backRoute. */
    historyBack: {
      type: Boolean,
      default: false
    },
    progressCurrent: {
      type: Number,
      default: 0
    },
    progressTotal: {
      type: Number,
      default: 1
    },
    color: {
      type: String,
      default: () => token('turquesa')
    },
    showEnergy: {
      type: Boolean,
      default: true
    },
    /** Solo en variant 'lesson': vidas del nivel rápido; con número se muestran en lugar de la energía. */
    lives: {
      type: Number,
      default: null
    }
  },
  emits: ['show-all', 'exit-lesson', 'energy-click', 'language-changed'],

  data() {
    return {
      authStore: useAuthStore(),
      isMobile: false,
      showLanguageModal: false,
      showRecoveryAnimation: false,
      recoveryTimer: null,
      stuck: false,     // encabezado de Inicio pegado arriba (tarjeta)
      energyOpen: false, // hoja de energía (EnergySheet)
    };
  },

  computed: {
    currentLanguageData() {
      if (!this.authStore.selectedLanguage) {
        return { color: languageColor(null), colorSoft: languageColor(null, 0.25), name: tr('js.vHeader.seleccionaIdioma'), flag: '🌐' };
      }

      // Idioma desde la BD (guardado en el store al elegirlo)
      const lang = this.authStore.currentLanguage;
      const src = this.authStore.selectedLangObj || this.authStore.selectedLanguage;
      return {
        ...(lang || {}),
        color: languageColor(src),
        colorSoft: languageColor(src, 0.25),
        name: lang?.name || this.authStore.selectedLanguage,
        flag: lang?.flag || '🌐',
      };
    },
  },

  methods: {
    /** Rayo de energía en Inicio y en los niveles: abre la hoja de energía. */
    openEnergy() {
      this.energyOpen = true;
      this.$emit('energy-click');
    },
    goBack(e, navigate) {
      // Sin esto, perfil → buscar → perfil hacía push del anterior y la flecha quedaba en bucle
      if (this.historyBack && window.history.state?.back) {
        e.preventDefault();
        this.$router.back();
        return;
      }
      navigate(e);
    },
    checkScreenSize() {
      this.isMobile = window.innerWidth < 768;
    },

    startRecoveryAnimation() {
      if (this.energyStore.currentEnergy < this.energyStore.maxEnergy) {
        this.showRecoveryAnimation = true;
        setTimeout(() => {
          this.showRecoveryAnimation = false;
        }, 3000);
      }
    },

    // Abre el modal de selección de idioma (mismo árbol Vue → Pinia accesible)
    openLanguageSelector() {
      this.showLanguageModal = true;
    },

    closeLanguageModal() {
      this.showLanguageModal = false;
    },

    // Recibe el objeto idioma completo desde VariantSelection (con icon/emoji de la BD)
    /** Encabezado de Inicio: tarjeta en cuanto la página baja un poco */
    onScroll() {
      this.stuck = (this.scroller?.scrollTop || 0) > 8;
    },

    async onLanguageSelected(langObj) {
      this.showLanguageModal = false;
      // El store ya fue actualizado por VariantSelection (setLanguage).
      // Emitimos el evento para que HomeView recargue los niveles sin reload.
      this.$emit('language-changed', langObj);
    },
  },

  mounted() {
    this.checkScreenSize();
    window.addEventListener('resize', this.checkScreenSize);
    if (this.variant === 'homeview') {
      // La página se desplaza dentro de #app (html y body no tienen scroll)
      this.scroller = document.getElementById('app');
      this.scroller?.addEventListener('scroll', this.onScroll, { passive: true });
      this.onScroll();
    }

    this.recoveryTimer = setInterval(() => {
      if (this.energyStore.currentEnergy < this.energyStore.maxEnergy) {
        this.startRecoveryAnimation();
      }
    }, 60000);
  },

  beforeUnmount() {
    window.removeEventListener('resize', this.checkScreenSize);
    this.scroller?.removeEventListener('scroll', this.onScroll);
    if (this.recoveryTimer) {
      clearInterval(this.recoveryTimer);
    }
  },
};
</script>

<style scoped>
@keyframes slow-pulse {
  0% {
    opacity: 0;
    transform: scale(0.9);
  }

  15% {
    opacity: 1;
    transform: scale(1);
  }

  50% {
    opacity: 1;
    transform: scale(1);
  }

  85% {
    opacity: 1;
    transform: scale(1);
  }

  100% {
    opacity: 0;
    transform: scale(0.9);
  }
}

.slow-pulse {
  animation: slow-pulse 5s ease-in-out 1 forwards;
}
</style>