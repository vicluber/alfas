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

        <!-- Plan Purchase Card (only for tourist/external users without plan) -->
        <div v-if="(userRole === 'tourist' || userRole === 'external_user') && !planStatusLoading && !planStatus.has_plan">
          <AlfasPlanCard @purchase="handlePlanPurchase" />
        </div>

        <!-- Plan Status Section (only for tourist/external users with active plan) -->
        <div v-if="(userRole === 'tourist' || userRole === 'external_user') && !planStatusLoading && planStatus.has_plan" class="form-section">
          <div class="section-header">
            <i class="pi pi-star section-icon"></i>
            <h3 class="section-title">Estado del Plan</h3>
          </div>
          <div class="section-body">
            <div class="plan-active-state">
              <div class="plan-status-header">
                <div class="status-badge-container">
                  <span :class="getStatusClass(planStatus.status)" class="status-badge">
                    <i :class="getStatusIcon(planStatus.status)"></i>
                    {{ getStatusText(planStatus.status) }}
                  </span>
                </div>
                <div class="status-message">{{ planStatus.status_message }}</div>
              </div>
              
              <div class="plan-details-grid">
                <div class="plan-detail-item" v-if="planStatus.days_remaining !== null">
                  <div class="detail-icon">
                    <i class="pi pi-calendar"></i>
                  </div>
                  <div class="detail-content">
                    <div class="detail-label">Días restantes</div>
                    <div class="detail-value highlight">{{ planStatus.days_remaining }} días</div>
                  </div>
                </div>
                
                <div class="plan-detail-item">
                  <div class="detail-icon">
                    <i class="pi pi-map-marker"></i>
                  </div>
                  <div class="detail-content">
                    <div class="detail-label">Destino</div>
                    <div class="detail-value">{{ planStatus.plan.city?.name || 'Plan Global' }}</div>
                  </div>
                </div>
                
                <div class="plan-detail-item">
                  <div class="detail-icon">
                    <i class="pi pi-dollar"></i>
                  </div>
                  <div class="detail-content">
                    <div class="detail-label">Precio pagado</div>
                    <div class="detail-value">${{ planStatus.plan.invoice?.total_price || 'N/A' }}</div>
                  </div>
                </div>
                
                <div class="plan-detail-item">
                  <div class="detail-icon">
                    <i class="pi pi-play"></i>
                  </div>
                  <div class="detail-content">
                    <div class="detail-label">Fecha de inicio</div>
                    <div class="detail-value">{{ formatDate(planStatus.plan.starting_date) }}</div>
                  </div>
                </div>
                
                <div class="plan-detail-item">
                  <div class="detail-icon">
                    <i class="pi pi-stop"></i>
                  </div>
                  <div class="detail-content">
                    <div class="detail-label">Fecha de fin</div>
                    <div class="detail-value">{{ formatDate(planStatus.plan.ending_date) }}</div>
                  </div>
                </div>
              </div>
            </div>
            
            <div class="plan-actions">
              <button 
                class="btn-primary refresh-btn"
                @click="refreshPlanStatus"
                :disabled="planStatusLoading"
              >
                <i class="pi pi-refresh" :class="{ 'pi-spin': planStatusLoading }"></i>
                <span>Actualizar estado</span>
              </button>
            </div>
        </div>
      </div>

        <!-- Loading state for plan check (only for tourist/external users) -->
        <div v-if="(userRole === 'tourist' || userRole === 'external_user') && planStatusLoading" class="form-section">
          <div class="section-body">
            <div class="plan-loading">
              <div class="loading-content">
                <i class="pi pi-spinner pi-spin loading-icon"></i>
                <p class="loading-text">Verificando estado del plan...</p>
              </div>
            </div>
          </div>
        </div>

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
import { storeToRefs } from 'pinia'
import { ref, onMounted } from 'vue'
import api from '../../services/api'
import { useToast } from 'primevue/usetoast'
import AlfasPlanCard from '@/js/components/common/AlfasPlanCard.vue'

const userStore = useUserStore();

const { firstName, lastName, email, address, postalCode, cityName, stateName, role: userRole } = storeToRefs(userStore);

// Plan status state
const planStatus = ref({ has_plan: false })
const planStatusLoading = ref(false)

// Password reset state
const passwordResetLoading = ref(false)
const toast = useToast()

// Optional className if passed as a prop or fixed default
const className = 'w-full'

const formatDate = (dateString) => {
  if (!dateString) return '-'
  const date = new Date(dateString)
  return date.toLocaleDateString('es-ES', {
    year: 'numeric',
    month: 'long', 
    day: 'numeric'
  })
}

const getStatusClass = (status) => {
  const classes = {
    'pending_activation': 'bg-warning',
    'scheduled': 'bg-info',
    'active': 'bg-success',
    'expired': 'bg-danger'
  }
  return classes[status] || 'bg-secondary'
}

const getStatusText = (status) => {
  const texts = {
    'pending_activation': 'Pendiente',
    'scheduled': 'Programado',
    'active': 'Activo',
    'expired': 'Expirado'
  }
  return texts[status] || 'Desconocido'
}

const getStatusIcon = (status) => {
  const icons = {
    'pending_activation': 'pi pi-clock',
    'scheduled': 'pi pi-calendar',
    'active': 'pi pi-check-circle',
    'expired': 'pi pi-times-circle'
  }
  return icons[status] || 'pi pi-question-circle'
}

const getStatusColor = (status) => {
  const colors = {
    'pending_activation': '#ffc107',
    'scheduled': '#17a2b8',
    'active': '#28a745',
    'expired': '#dc3545'
  }
  return colors[status] || '#6c757d'
}

const fetchPlanStatus = async () => {
  if (!email.value) return
  
  planStatusLoading.value = true
  try {
    const response = await api.checkPlanStatus(email.value)
    planStatus.value = response.data
  } catch (error) {
    console.error('Error fetching plan status:', error)
    planStatus.value = { has_plan: false }
  } finally {
    planStatusLoading.value = false
  }
}

const refreshPlanStatus = () => {
  fetchPlanStatus()
}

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

const handlePlanPurchase = (planData) => {
  toast.add({
    severity: 'info',
    summary: 'Plan de Compra',
    detail: `Procesando compra del plan: $${planData.price}/${planData.period}`,
    life: 3000
  })
}

onMounted(() => {
  if (userRole.value === 'tourist' || userRole.value === 'external_user') {
    fetchPlanStatus()
  }
})
</script>

<style lang="scss" scoped>
@import '/resources/css/user-settings.scss';
</style>
