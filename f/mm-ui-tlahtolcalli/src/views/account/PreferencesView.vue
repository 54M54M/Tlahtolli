<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" title="Preferencias" show-back back-route="/app/perfil/ajustes" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-20 md:pb-8 w-full md:max-w-md mx-auto">
            <SettingsPanel />
        </main>
    </div>
</template>

<script setup>
// Preferencias de aprendizaje: relieve de las opciones y recordatorio diario (Perfil → Ajustes)
import Header from '../../components/layout/vHeader.vue'
import SettingsPanel from '../../components/account/SettingsPanel.vue'
</script>
