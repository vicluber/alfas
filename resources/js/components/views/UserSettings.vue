<template>
<div class="user-settings-container">
  <div class="settings-background">
    <div class="settings-content">
      <div class="settings-header">
        <div class="header-content">
          <div class="header-icon">
            <i class="pi pi-user"></i>
          </div>
          <h1 class="settings-title">Configuración de Perfil</h1>
          <p class="settings-subtitle">Gestiona tu información personal y estado del plan</p>
        </div>
      </div>
      
      <div class="settings-body">
      
        <!-- User Information Section -->
        <div class="form-section">
          <div class="section-header">
            <i class="pi pi-id-card section-icon"></i>
            <h3 class="section-title">Información Personal</h3>
          </div>
          <div class="section-body">
            <div class="info-grid">
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-user"></i>
                  Nombre
                </div>
                <div class="info-value">{{ firstName || 'No especificado' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-user"></i>
                  Apellido
                </div>
                <div class="info-value">{{ lastName || 'No especificado' }}</div>
              </div>
              <div class="info-item full-width">
                <div class="info-label">
                  <i class="pi pi-envelope"></i>
                  Email
                </div>
                <div class="info-value">{{ email || 'No especificado' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-map-marker"></i>
                  Dirección
                </div>
                <div class="info-value">{{ address || 'No especificada' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-hashtag"></i>
                  Código Postal
                </div>
                <div class="info-value">{{ postalCode || 'No especificado' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-globe"></i>
                  Provincia
                </div>
                <div class="info-value">{{ stateName || 'No especificada' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-building"></i>
                  Ciudad
                </div>
                <div class="info-value">{{ cityName || 'No especificada' }}</div>
              </div>
            </div>
        </div>
      </div>

        <!-- Tourist User Settings (plan functionality for tourists) -->
        <TouristUserSettings v-if="userRole === 'tourist'" />

        <!-- External User Settings (plan functionality for external users) -->
        <ExternalUserSettings v-if="userRole === 'external_user'" />

        <!-- Business Logo Section (only for business users) -->
        <BusinessUserSettings v-if="userRole === 'business_user'" />

        <!-- Password Change Section -->
        <div class="form-section">
          <div class="section-header">
            <i class="pi pi-lock section-icon"></i>
            <h3 class="section-title">Cambiar Contraseña</h3>
          </div>
          <div class="section-body">
            <div class="password-section">
              <div class="password-info">
                <p class="password-description">
                  Por seguridad, el cambio de contraseña se realiza mediante un enlace enviado a tu email.
                </p>
              </div>
              <div class="password-actions">
                <button 
                  class="btn-primary change-password-btn" 
                  type="button"
                  @click="sendPasswordResetEmail"
                  :disabled="passwordResetLoading"
                >
                  <i class="pi pi-spinner pi-spin" v-if="passwordResetLoading"></i>
                  <i class="pi pi-envelope" v-else></i>
                  <span>{{ passwordResetLoading ? 'Enviando...' : 'Cambiar Contraseña' }}</span>
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>
</template>
<script setup>
import FormInputField from '../../../js/components/common/form-fields/FormInputField.vue'
import InputText from 'primevue/inputtext'
import { useUserStore } from '../../stores/user'
import { usePeopleStore } from '../../stores/people'
import { storeToRefs } from 'pinia'
import { ref } from 'vue'
import api from '../../services/api'
import { useToast } from 'primevue/usetoast'
import BusinessUserSettings from '@/js/components/dashboards/business-components/BusinessUserSettings.vue'
import TouristUserSettings from '@/js/components/dashboards/tourist-components/TouristUserSettings.vue'
import ExternalUserSettings from '@/js/components/dashboards/external-components/ExternalUserSettings.vue'

const userStore = useUserStore();
const peopleStore = usePeopleStore();

const { email, role: userRole } = storeToRefs(userStore);
const { firstName, lastName, address, postalCode, cityName, stateName } = storeToRefs(peopleStore);

// Password reset state
const passwordResetLoading = ref(false)
const toast = useToast()

const sendPasswordResetEmail = async () => {
  if (!email.value) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se encontró el email del usuario.',
      life: 3000,
    })
    return
  }

  passwordResetLoading.value = true
  try {
    await api.forgotPassword({ email: email.value })
    toast.add({
      severity: 'success',
      summary: 'Email enviado',
      detail: 'Se ha enviado un enlace para cambiar tu contraseña a tu email.',
      life: 5000,
    })
  } catch (error) {
    const message = error.response?.data?.message || 'Error al enviar el email. Por favor, inténtalo de nuevo.'
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: message,
      life: 3000,
    })
  } finally {
    passwordResetLoading.value = false
  }
}

</script>

<style lang="scss" scoped>
@import '/resources/css/user-settings.scss';
</style>
