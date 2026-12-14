<template>
    <div class="mx-auto max-w-4xl">

        <!-- Componente de Sistema de Escritura -->
        <WritingSystem :writing-system="writingSystem" :syllabary-data="syllabaryData"
            :alphabet-by-type="alphabetByType" :vowels-data="vowelsData" :long-vowels="longVowels"
            :basic-consonants="basicConsonants" :special-combinations="specialCombinations" @select-vowel="selectVowel"
            @select-syllable="selectSyllable" @select-letter="selectLetter" @select-empty="selectEmpty"
            @select-long-vowel="selectLongVowel" @select-alphabet-letter="selectAlphabetLetter" class="mb-4" />

        <!-- Detalle de la letra: sonido, pista y sílabas (xa = sha) -->
        <LetterSheet :letter="selectedAlphabetLetterData" :focus="selectedFocus" @close="selectedAlphabetLetterData = null" />

        <!-- ========== PANEL DE INFORMACIÓN DEL SISTEMA DE ESCRITURA ========== -->
        <div class="rounded-2xl bg-slate-800/60 p-4 sm:p-6 mb-14 md:mb-[-30px]">
            <div class="text-slate-300">
                <!-- Encabezado -->
                <div class="text-center mb-6">
                    <h2 class="text-xl font-semibold text-cyan-400 mb-2">
                        {{ $t('SyllabaryContent.notasSobreEl0', [writingSystemInfo.name]) }}
                    </h2>
                    <p class="text-slate-400 text-sm">
                        {{ writingSystemInfo.description }}
                    </p>
                </div>
                <!-- Características principales -->
                <div class="grid grid-cols-1 gap-6">
                    <!-- Notas importantes -->
                    <div class="bg-slate-700/50 rounded-lg p-4 border border-slate-600">
                        <ul class="space-y-2 text-sm">
                            <li v-for="(note, index) in writingSystemInfo.notes" :key="index" class="flex items-start">
                                <span class="text-cyan-400 mr-2 mt-1 flex-shrink-0">•</span>
                                <span class="text-slate-300">{{ note }}</span>
                            </li>
                        </ul>
                    </div>
                </div>

            </div>
        </div>
    </div>
</template>

<script setup>
import { ref, watch, onMounted } from 'vue';
import { useAuthStore } from '../../stores/auth';
import { SyllabaryRepository } from '../../data/repositories/SyllabaryRepository.js';
import WritingSystem from '../../components/language/WritingSystem.vue';
import LetterSheet from '../../components/language/LetterSheet.vue';
import { t as tr } from '../../i18n/index.js'

const authStore = useAuthStore();
const syllabaryRepo = new SyllabaryRepository();

const selectedSyllableInfo = ref(null);
const selectedAlphabetLetterData = ref(null);

// Datos reactivos inicializados con defaults
const writingSystem = ref('alphabet');
const syllabaryData = ref([]);
const vowelsData = ref({});
const longVowels = ref(null);
const basicConsonants = ref([]);
const specialCombinations = ref([]);
const alphabetByType = ref({ vowels: [], consonants: [], ejectives: [], longVowels: [], groups: [] });
const writingSystemInfo = ref({ name: tr('js.SyllabaryContent.sistemaDeEscritura'), description: '', notes: [] });

// Carga async de todos los datos
async function loadData() {
    const langId = authStore.selectedLangId;
    if (!langId) return;

    try {
        writingSystem.value = await syllabaryRepo.getWritingSystem(langId);
    } catch (e) {
        writingSystem.value = 'alphabet';
    }

    try {
        syllabaryData.value = await syllabaryRepo.getSyllabary(langId);
    } catch (e) {
        syllabaryData.value = [];
    }

    try {
        vowelsData.value = await syllabaryRepo.getVowels(langId);
    } catch (e) {
        vowelsData.value = {};
    }

    try {
        longVowels.value = await syllabaryRepo.getLongVowels(langId);
    } catch (e) {
        longVowels.value = null;
    }

    try {
        const consonants = await syllabaryRepo.getConsonants(langId);
        basicConsonants.value = consonants.filter(
            entry => !entry.notes || !entry.notes.includes('glotalizada')
        );
    } catch (e) {
        basicConsonants.value = [];
    }

    try {
        specialCombinations.value = await syllabaryRepo.getSpecialCharacters(langId);
    } catch (e) {
        specialCombinations.value = [];
    }

    try {
        alphabetByType.value = await syllabaryRepo.getAlphabetByType(langId);
    } catch (e) {
        alphabetByType.value = { vowels: [], consonants: [], ejectives: [], longVowels: [] };
    }

    try {
        writingSystemInfo.value = await syllabaryRepo.getCurrentWritingSystemInfo(langId);
    } catch (e) {
        writingSystemInfo.value = { name: tr('js.SyllabaryContent.sistemaDeEscritura'), description: '', notes: [] };
    }
}

onMounted(loadData);
watch(() => authStore.selectedLangId, loadData);

// ========== FUNCIONES DE SELECCIÓN ==========
// Alfabeto y silabario abren la misma ventana (LetterSheet) con la entrada completa de la letra
const selectedFocus = ref('');

function open(entry, focus = '') {
    if (!entry) return;
    selectedAlphabetLetterData.value = entry;
    selectedFocus.value = focus;
    selectedSyllableInfo.value = null;
}

async function entryOf(predicate) {
    const all = await syllabaryRepo.getSyllabary(authStore.selectedLangId);
    return all.find(predicate) || null;
}

const selectVowel = async (vowel) => {
    open(await entryOf(e => e.type === 'vowel' && e.letter === vowel));
};

const selectSyllable = (entry, vowel) => {
    const raw = entry?.syllables?.[vowel];
    open(entry, raw ? String(raw).split(' ')[0] : '');
};

const selectLetter = (entry) => open(entry);

const selectEmpty = () => { };

const selectLongVowel = async (vowel) => {
    const letter = longVowels.value?.[vowel];
    open(await entryOf(e => e.type === 'longVowel' && e.letter === letter));
};

const selectAlphabetLetter = (letter) => open(letter);
</script>