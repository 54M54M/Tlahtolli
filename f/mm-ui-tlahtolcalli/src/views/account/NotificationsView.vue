<template>
    <div class="bg-surface-0 text-white md:pt-4">
        <Header variant="simple" :title="$t('NotificationsView.notificaciones')" show-back back-route="/app/perfil/ajustes" class="pt-6 md:pt-5" />

        <main class="pt-0 md:py-2 pb-20 md:pb-8 w-full md:max-w-md mx-auto">
            <NotificationsPanel />
        </main>
    </div>
</template>

<script setup>
// Avisos en este dispositivo: recordatorio diario y seguidores (Perfil → Ajustes → Notificaciones)
import Header from '../../components/layout/vHeader.vue'
import NotificationsPanel from '../../components/account/NotificationsPanel.vue'
</script>
