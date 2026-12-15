// src/data/app/layoutMode.js
// Pantalla completa (sin menús a los lados en escritorio), como en las lecciones. La usan las vistas con
// portada + juego en la misma ruta (memorama, repaso de errores): la portada lleva menús, el juego no.
import { ref } from 'vue'

export const lessonMode = ref(false)
