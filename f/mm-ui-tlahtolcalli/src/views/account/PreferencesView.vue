<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('PreferencesView.preferencias')" show-back back-route="/app/perfil/ajustes" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-20 md:pb-8 w-full md:max-w-md mx-auto">
            <LangPicker class="mb-4" />
            <LearningPrefsPanel />
        </main>
    </div>
</template>

<script setup>
// Preferencias de las lecciones: sonido, vibración, animaciones, mensajes y relieve (Perfil → Ajustes → Preferencias)
import Header from '../../components/layout/vHeader.vue'
import LearningPrefsPanel from '../../components/account/LearningPrefsPanel.vue'
import LangPicker from '../../components/account/LangPicker.vue'
</script>
