<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('PrivacySettingsView.privacidad')" show-back back-route="/app/perfil/ajustes" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-20 md:pb-8 w-full md:max-w-md mx-auto">
            <PrivacyPanel />
        </main>
    </div>
</template>

<script setup>
// Perfil público, usuarios bloqueados y tus datos (Perfil → Ajustes → Privacidad)
import Header from '../../components/layout/vHeader.vue'
import PrivacyPanel from '../../components/account/PrivacyPanel.vue'
</script>
