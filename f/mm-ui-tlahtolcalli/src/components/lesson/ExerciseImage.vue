<template>
    <!-- shrink-0: junto a la burbuja de diálogo, la imagen no se aplasta; el texto es el que salta de línea -->
    <!-- Personajes verticales con fondo transparente (207×280): object-contain para que no se recorten -->
    <div class="w-28 h-28 min-[380px]:w-36 min-[380px]:h-36 md:w-48 md:h-48 shrink-0">
        <img :src="currentImage" :alt="altText" :class="imageClasses" @error="handleImageError" />
    </div>
</template>

<script>
// Sin imagen del personaje se usa una de Toch (antes era assets/300x300.png, que ya no existe)
import { toch, TOCH_BIENVENIDA } from '../../data/app/toch.js';
const placeholder = toch(TOCH_BIENVENIDA);

// Importar todas las imágenes disponibles
const imageContext = import.meta.glob('../../assets/exercises/*.webp', { eager: true });

// Mapeo de nombres de personajes para consistencia
const CHARACTER_MAP = {
    // las imagenes estaban dando error, asi que cree esto, posiblemente ya no se use pero no quiero quitarlo jaja
    'citlali': 'citlali',
    'coltzin': 'coltzin',
    'neza': 'neza',
    'tonatiuh': 'tonatiuh',
    'xochitl': 'xochitl',
    'aquetzalli': 'aquetzalli',
    'yohualli': 'yohualli',
    'ctllall': 'citlali'
};

export default {
    name: 'ExerciseImage',
    props: {
        characterName: {
            type: String,
            default: 'citlali' // Default explícito
        },
        imageState: {
            type: Boolean,
            default: true
        },
        altText: {
            type: String,
            default: 'Ejercicio'
        },
        showAnswer: {
            type: Boolean,
            default: false
        },
        customClasses: {
            type: String,
            default: 'w-28 h-28 min-[380px]:w-36 min-[380px]:h-36 md:w-48 md:h-48 object-contain object-bottom'
        }
    },
    computed: {
        currentImage() {
            const normalizedCharacter = this.normalizeCharacterName(this.characterName);
            const stateSuffix = this.imageState ? 'true' : 'false';
            const imageName = `${normalizedCharacter}-${stateSuffix}.webp`;

            // console.log(`Buscando imagen: ${imageName}`);
            // console.log(`Imágenes disponibles:`, Object.keys(imageContext));

            // Buscar imagen exacta
            const imagePath = Object.keys(imageContext).find(path =>
                path.includes(imageName)
            );

            if (imagePath && imageContext[imagePath]) {
                // console.log(`Imagen encontrada: ${imageName}`);
                return imageContext[imagePath].default;
            }

            // Fallback: estado opuesto
            const fallbackStateSuffix = !this.imageState ? 'true' : 'false';
            const fallbackImageName = `${normalizedCharacter}-${fallbackStateSuffix}.webp`;
            const fallbackPath = Object.keys(imageContext).find(path =>
                path.includes(fallbackImageName)
            );

            if (fallbackPath && imageContext[fallbackPath]) {
                console.log(`Usando fallback: ${fallbackImageName}`);
                return imageContext[fallbackPath].default;
            }

            // Fallback: cualquier imagen del personaje
            const anyCharacterPath = Object.keys(imageContext).find(path =>
                path.toLowerCase().includes(normalizedCharacter.toLowerCase())
            );

            if (anyCharacterPath && imageContext[anyCharacterPath]) {
                // console.log(`Usando imagen alternativa: ${anyCharacterPath}`);
                return imageContext[anyCharacterPath].default;
            }

            console.warn(`Usando placeholder para: ${normalizedCharacter}`);
            return placeholder;
        },
        imageClasses() {
            return this.customClasses;
        }
    },
    methods: {
        normalizeCharacterName(name) {
            if (!name) return 'citlali';

            const normalized = name.toLowerCase().trim();
            return CHARACTER_MAP[normalized] || 'citlali';
        },
        handleImageError(event) {
            console.error('Error cargando imagen del personaje:', {
                originalName: this.characterName,
                normalizedName: this.normalizeCharacterName(this.characterName),
                imageState: this.imageState,
                event: event
            });

            this.$emit('image-error', {
                characterName: this.characterName,
                imageState: this.imageState
            });
        }
    }
};
</script>