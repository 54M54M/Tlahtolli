<template>
    <!-- Escritorio: ocupa la pantalla arriba de la barra del botón y centra el contenido, sin scroll de la página -->
    <div class="md:fixed md:inset-x-0 md:top-0 md:bottom-[90px] md:!mt-0 md:z-30 md:bg-surface-0 md:flex md:overflow-y-auto">
    <Card class="text-center md:px-6 w-full md:max-w-lg md:m-auto">  <!-- mismo ancho que KeepGoing en escritorio -->
        <!-- Paso 2: racha (fuego que se enciende + días), con frase al azar en el botón -->
        <StreakCelebration v-if="step === 'streak'" :result="streak" @continue="afterStreak" />
        <!-- Paso 3: tomīn que cayeron al costal (solo si se ganaron; sin conexión se pagan al sincronizar) -->
        <TominReward v-else-if="step === 'tomin'" :result="tomin" @continue="leave" />

        <template v-else>
        <!-- Título principal -->
        <h2 class="text-xl font-semibold mb-4">{{ title }}</h2>

        <!-- Imagen de Toch -->
        <TochImage :performance="performance" :lessonTime="lessonTime" />

        <!-- Mensaje según aciertos, tiempo y EXP (src/data/learning/lessonResult.js); se apaga con «Mensajes de ánimo» -->
        <div v-if="motivation && result" class="mb-5 -mt-1" role="status">
            <p class="text-2xl md:text-3xl font-extrabold font-display text-cempasuchil">{{ result.title }}</p>
            <p class="mt-1 text-base md:text-lg text-gray-200 max-w-sm mx-auto">{{ result.text }}</p>
        </div>

        <!-- Métricas de desempeño: misma altura en las 3 (título a 2 renglones fijos, valor centrado) -->
        <div class="grid grid-cols-3 gap-3 md:gap-4 mb-6">
            <div v-for="m in metrics" :key="m.key" :class="m.bg" class="rounded-xl p-1 flex flex-col">
                <div class="min-h-[2.6em] px-1 flex items-center justify-center text-[11px] md:text-[15px] leading-tight font-bold uppercase text-surface-0">
                    {{ m.label }}
                </div>
                <div class="flex-1 bg-surface-0 rounded-lg py-4 md:py-5 flex items-center justify-center">
                    <span :class="m.color" class="text-lg md:text-2xl font-bold tabular-nums">{{ m.value }}</span>
                </div>
            </div>
        </div>

        <!-- Mensaje de estadísticas (solo para QuickLevel) -->
        <p v-if="showStats" class="mb-4 text-gray-300">
            {{ $t('CompletionMessage.hasCompletado0De1', [correctAnswersCount, totalExercises]) }}
        </p>

        <!-- Terminada sin conexión: se envía al reconectar -->
        <div v-if="pendingSync" role="status" class="mb-4 p-3 rounded-lg bg-amber-500/10 border border-amber-500/40 text-sm text-amber-200">
          {{ $t('CompletionMessage.pareceQueEstasOfflineTranquilo') }}
        </div>

        <!-- Sección de desbloqueo -->
        <div v-if="showUnlockSection && !pendingSync" class="mb-4">
            <!-- Mensaje de desbloqueo exitoso -->
            <div v-if="unlockedNextLevelUnit && performance >= 0.8" class="p-4 bg-green-900/20 rounded-lg">
                <!--h3 class="font-semibold text-green-400 mb-2">¡Nuevo Nivel Desbloqueado!</h3>
                <p class="text-sm">¡Felicidades! Has desbloqueado la Unidad 1 del Nivel {{ nextLevelId }}</p-->
                <div class="mt-2 flex items-center justify-center gap-2">
                    <span class="w-2 h-2 bg-green-400 rounded-full"></span>
                    <span class="text-sm">{{ $t('CompletionMessage.nivel0Unidad1Disponible', [nextLevelNum || '']) }}</span>
                </div>
            </div>

            <!-- Mensaje de nivel insuficiente -->
            <div v-else-if="performance < 0.8" class="p-2 bg-yellow-900/20 rounded-lg">
                <h3 class="font-semibold text-yellow-400 mb-2">{{ $t('CompletionMessage.siguePracticando') }}</h3>
                <p class="text-sm">{{ $t('CompletionMessage.necesitasAlMenos80De') }}</p>
            </div>
        </div>

        <!-- Botón de acción -->
        <div class="flex flex-col fixed bottom-0 left-0 right-0 p-4 bg-surface-0 md:fixed md:bottom-0 md:left-0 md:right-0 md:z-40 md:p-4 md:m-0 md:max-w-none md:bg-surface-0">
            <div class="w-full flex flex-col gap-3 md:flex-row md:max-w-2xl md:mx-auto md:p-[4px]">
                <button type="button" @click="next" data-tl-sound="claim"
                    class="bg-turquesa-deep hover:bg-turquesa-deeper text-white font-extrabold py-3 px-6 rounded-lg transition-colors w-full uppercase">
                    {{ buttonText || $t('CompletionMessage.recibirExp') }}
                </button>
            </div>
        </div>
        </template>

    </Card>
    </div>
</template>

<script>
import { feedback } from '../../data/app/feedback.js';
import { motivationOn, streakScreenOn } from '../../data/account/uiPrefs.js';
import Card from '../ui/Card.vue';
import TochImage from '../ui/TochImage.vue';
import StreakCelebration from '../streak/StreakCelebration.vue';
import TominReward from '../tianquiz/TominReward.vue';
import { lastTomin } from '../../data/tianquiz/tianquiz.js';
import { leaveTo } from '../../router/leave.js';
import { lastStreak } from '../../data/learning/streak.js';
import {pendingCount} from "../../offline/status.js";
import { t as tr } from '../../i18n/index.js'
import { countUp, resultMessage } from '../../data/learning/lessonResult.js';
import { countEvent } from '../../data/app/analytics.js';

export default {
    name: 'CompletionMessage',
    components: {
        Card,
        TochImage,
        StreakCelebration,
        TominReward
    },
    data() {
        return { step: 'results', shownExp: 0, shownPct: 0, result: null, stops: [] };
    },
    mounted() {
        feedback('complete');   // sonido de final exitoso (src/data/app/feedback.js)
        countEvent('leccion-terminada');
        // EXP y aciertos suben desde 0 (src/data/learning/lessonResult.js)
        this.stops.push(countUp(this.totalExp, (n) => { this.shownExp = n; }));
        this.stops.push(countUp(Math.round(this.performance * 100), (n) => { this.shownPct = n; }, { duration: 900, delay: 400 }));
        this.result = resultMessage({ performance: this.performance, seconds: this.lessonTime, xp: this.totalExp });
    },
    beforeUnmount() {
        this.stops.forEach((stop) => stop());
    },
    watch: {
        // El EXP del servidor puede llegar después de montar: vuelve a contar hasta el valor final
        totalExp(n, old) {
            if (n === old) return;
            this.stops.push(countUp(n, (v) => { this.shownExp = v; }, { delay: 0, duration: 700 }));
        },
    },
    props: {
        // Propiedades básicas
        title: {
            type: String,
            required: true
        },
        backRoute: {
            type: String,
            required: true
        },
        buttonText: {
            type: String,
            default: ''
        },

        // Se terminó sin conexión (quedó en la cola de envíos)
        pendingSync: {
            type: Boolean,
            default: false
        },

        // Propiedades para QuickLevel
        showStats: {
            type: Boolean,
            default: false
        },
        correctAnswersCount: {
            type: Number,
            default: 0
        },
        totalExercises: {
            type: Number,
            default: 0
        },

        // Propiedades de desempeño
        performance: {
            type: Number,
            default: 0
        },
        lessonTime: {
            type: Number, // tiempo en segundos
            default: 0
        },

        // Propiedades de desbloqueo
        showUnlockSection: {
            type: Boolean,
            default: false
        },
        unlockedNextLevelUnit: {
            type: Boolean,
            default: false
        },
        nextLevelId: {
            type: [String, Number],
            default: null
        },
        /** Número del nivel que ve la persona (levelNum), no el id de la BD */
        nextLevelNum: {
            type: [String, Number],
            default: null
        },
        earnedExp: {
            type: Number,
            default: null
        }
    },
    computed: {
        /** Racha antes/después de esta lección (la guarda lessonApi al terminar); null si falló el envío */
        streak() {
            return lastStreak.value;
        },
        /** Tomīn ganados en esta lección ({ earned, balance, items }); null si no hubo */
        tomin() {
            return lastTomin.value?.earned > 0 ? lastTomin.value : null;
        },
        // Calcular EXP basado en desempeño y tiempo
        totalExp() {
            // Si se proporcionó earnedExp, usarlo directamente
            if (this.earnedExp !== null) {
                return this.earnedExp;
            }

            // Fallback al cálculo antiguo
            const baseExp = 100;
            const performanceBonus = Math.round(this.performance * 50);
            const timeBonus = this.calculateTimeBonus();

            return baseExp + performanceBonus + timeBonus;
        },

        // Mensaje basado en porcentaje de aciertos
        performanceMessage() {
            if (this.performance >= 0.95) return tr('js.CompletionMessage.increible');
            if (this.performance >= 0.70) return tr('js.CompletionMessage.buenTrabajo');
            return tr('js.CompletionMessage.bien');
        },

        // Formatear tiempo (mm:ss)
        formattedTime() {
            const minutes = Math.floor(this.lessonTime / 60);
            const seconds = this.lessonTime % 60;
            return `${minutes}:${seconds.toString().padStart(2, '0')}`;
        },

        motivation() {
            return motivationOn.value;
        },
        metrics() {
            return [
                { key: 'exp', label: tr('js.CompletionMessage.expTotales'), value: `${this.shownExp} EXP`, bg: 'bg-cempasuchil', color: 'text-cempasuchil' },
                { key: 'pct', label: motivationOn.value ? this.performanceMessage : tr('js.CompletionMessage.precision'), value: `${this.shownPct}%`, bg: 'bg-turquesa', color: 'text-turquesa' },
                { key: 'time', label: motivationOn.value ? this.timeMessage : tr('js.CompletionMessage.tiempo'), value: this.formattedTime, bg: 'bg-azul-maya', color: 'text-azul-maya' },
            ];
        },

        // Mensaje basado en tiempo
        timeMessage() {
            const minutes = Math.floor(this.lessonTime / 60);

            if (minutes < 3) return tr('js.CompletionMessage.queVeloz');
            if (minutes < 6) return tr('js.CompletionMessage.imparable');
            return tr('js.CompletionMessage.buenRitmo');
        }
    },
    methods: {
      pendingCount,
        /**
         * Tras EXP, aciertos y tiempo: la racha, solo si esta lección la encendió hoy (lit).
         * Si ya estaba encendida no se vuelve a mostrar hasta que haga falta encenderla otra vez (otro día).
         * Luego los tomīn ganados (TominReward).
         */
        next() {
            // La celebración de la racha se puede apagar en Preferencias (src/data/account/uiPrefs.js)
            if (this.step === 'results' && this.streak?.lit && streakScreenOn.value) {
                this.show('streak');
                return;
            }
            this.afterStreak();
        },
        /** Después de la racha: el costal con los tomīn ganados, si hubo. */
        afterStreak() {
            if (this.tomin && this.step !== 'tomin') {
                this.show('tomin');
                return;
            }
            this.leave();
        },
        show(step) {
            this.step = step;
            window.scrollTo?.({ top: 0 });
            document.getElementById('app')?.scrollTo?.({ top: 0 });
        },
        /** Salir sin dejar la lección en el historial (src/router/leave.js). */
        leave() {
            leaveTo(this.$router, this.backRoute);
        },
        // Calcular bonus por tiempo (más rápido = más bonus)
        calculateTimeBonus() {
            const minutes = Math.floor(this.lessonTime / 60);

            if (minutes < 3) return 30; // Bonus máximo por velocidad
            if (minutes < 6) return 20;
            if (minutes < 10) return 10;
            return 5; // Bonus mínimo
        }
    }
};
</script>