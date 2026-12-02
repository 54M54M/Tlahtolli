<template>
    <div class="bg-surface-0 text-white pt-4">
        <Header variant="simple" title="Preferencias" show-back back-route="/app/perfil" class="pt-6 md:pt-5" />

        <main class="pt-14 md:pt-10 pb-20 md:pb-8 w-full max-w-md mx-auto">
            <SettingsPanel />
        </main>
    </div>
</template>

<script setup>
// Preferencias de aprendizaje: relieve de las opciones y recordatorio diario (Perfil → Ajustes)
import Header from '../components/vHeader.vue'
import SettingsPanel from '../components/SettingsPanel.vue'
</script>
