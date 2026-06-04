<template>
  <!-- Plan Purchase Card (when no plan OR plan is expired) -->
  <div v-if="!planStatusLoading && (!planStatus.has_plan || !planStatus.is_currently_active)">
    <!-- Small expired plan notice (only if they had a plan before) -->
    <div v-if="planStatus.has_plan && !planStatus.is_currently_active" class="expired-plan-notice">
      <i class="pi pi-info-circle"></i>
      <span>
        Tu último plan de <strong>{{ planStatus.plan.alfa_module?.name || 'Turismo' }}</strong>
        expiró el {{ formatDate(planStatus.plan.ending_at) }}
      </span>
    </div>

    <AlfasPlanCard @purchase="handlePlanPurchase" />
  </div>

  <!-- Plan Status Section (only when active plan exists) -->
  <div v-if="!planStatusLoading && planStatus.has_plan && planStatus.is_currently_active" class="form-section">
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
              <div class="detail-value highlight">{{ formatDaysRemaining(planStatus.days_remaining) }}</div>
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
              <i class="pi pi-tag"></i>
            </div>
            <div class="detail-content">
              <div class="detail-label">Módulo</div>
              <div class="detail-value">{{ planStatus.plan.alfa_module?.name || 'No especificado' }}</div>
            </div>
          </div>
          
          <div class="plan-detail-item">
            <div class="detail-icon">
              <i class="pi pi-play"></i>
            </div>
            <div class="detail-content">
              <div class="detail-label">Fecha de inicio</div>
              <div class="detail-value">{{ formatDate(planStatus.plan.starting_at) }}</div>
            </div>
          </div>
          
          <div class="plan-detail-item">
            <div class="detail-icon">
              <i class="pi pi-stop"></i>
            </div>
            <div class="detail-content">
              <div class="detail-label">Fecha de fin</div>
              <div class="detail-value">{{ formatDate(planStatus.plan.ending_at) }}</div>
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

  <!-- Loading state for plan check -->
  <div v-if="planStatusLoading" class="form-section">
    <div class="section-body">
      <div class="plan-loading">
        <div class="loading-content">
          <i class="pi pi-spinner pi-spin loading-icon"></i>
          <p class="loading-text">Verificando estado del plan...</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useUserStore } from '@/js/stores/user'
import { storeToRefs } from 'pinia'
import { useToast } from 'primevue/usetoast'
import api from '@/js/services/api'
import AlfasPlanCard from '@/js/components/common/AlfasPlanCard.vue'

const userStore = useUserStore()
const { email } = storeToRefs(userStore)
const toast = useToast()

// Plan status state
const planStatus = ref({ has_plan: false })
const planStatusLoading = ref(false)

const formatDate = (dateString) => {
  if (!dateString) return '-'
  const date = new Date(dateString)
  return date.toLocaleDateString('es-ES', {
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  })
}

const formatDaysRemaining = (days) => {
  if (days === 0) return '¡Último día!'
  if (days === 1) return '1 día'
  return `${days} días`
}

const getStatusClass = (status) => {
  const classes = {
    'pending_activation': 'bg-warning',
    'scheduled': 'bg-info',
    'active': 'bg-success'
  }
  return classes[status] || 'bg-secondary'
}

const getStatusText = (status) => {
  const texts = {
    'pending_activation': 'Pendiente',
    'scheduled': 'Programado',
    'active': 'Activo'
  }
  return texts[status] || 'Desconocido'
}

const getStatusIcon = (status) => {
  const icons = {
    'pending_activation': 'pi pi-clock',
    'scheduled': 'pi pi-calendar',
    'active': 'pi pi-check-circle'
  }
  return icons[status] || 'pi pi-question-circle'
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

const handlePlanPurchase = (planData) => {
  toast.add({
    severity: 'info',
    summary: 'Plan de Compra',
    detail: `Procesando compra del plan: $${planData.price}/${planData.period}`,
    life: 3000
  })
}

onMounted(() => {
  fetchPlanStatus()
})
</script>

<style scoped>
/* Expired Plan Notice - Small and Minimal */
.expired-plan-notice {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 1rem 1.25rem;
  margin-bottom: 1.5rem;
  background: rgba(255, 255, 255);
  border-left: 4px solid #ffc107;
  border-radius: 8px;
  font-size: 0.95rem;
  color: #856404;
  animation: slideIn 0.4s ease-out;
}

.expired-plan-notice i {
  font-size: 1.2rem;
  color: #ffc107;
  flex-shrink: 0;
}

.expired-plan-notice span {
  line-height: 1.5;
}

.expired-plan-notice strong {
  color: #664d03;
  font-weight: 600;
}

@keyframes slideIn {
  from {
    opacity: 0;
    transform: translateY(-10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Responsive */
@media (max-width: 768px) {
  .expired-plan-notice {
    font-size: 0.875rem;
    padding: 0.875rem 1rem;
  }

  .expired-plan-notice i {
    font-size: 1rem;
  }
}
</style>
