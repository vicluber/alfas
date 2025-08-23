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
        <div class="settings-card">
          <div class="card-header">
            <div class="card-header-content">
              <i class="pi pi-id-card card-icon"></i>
              <h3 class="card-title">Información Personal</h3>
            </div>
          </div>
          <div class="card-body">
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

        <!-- Plan Status Section -->
        <div class="settings-card">
          <div class="card-header">
            <div class="card-header-content">
              <i class="pi pi-star card-icon"></i>
              <h3 class="card-title">Estado del Plan</h3>
            </div>
          </div>
          <div class="card-body">
            <div v-if="planStatusLoading" class="plan-loading">
              <div class="loading-content">
                <i class="pi pi-spinner pi-spin loading-icon"></i>
                <p class="loading-text">Verificando estado del plan...</p>
              </div>
            </div>
            
            <div v-else-if="!planStatus.has_plan" class="no-plan-state">
              <div class="no-plan-content">
                <i class="pi pi-info-circle no-plan-icon"></i>
                <h4 class="no-plan-title">No tienes ningún plan activo</h4>
                <p class="no-plan-subtitle">Adquiere un plan para acceder a descuentos exclusivos</p>
              </div>
            </div>
          
            <div v-else class="plan-active-state">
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
                class="refresh-btn"
                @click="refreshPlanStatus"
                :disabled="planStatusLoading"
              >
                <i class="pi pi-refresh" :class="{ 'pi-spin': planStatusLoading }"></i>
                <span>Actualizar estado</span>
              </button>
            </div>
        </div>
      </div>

        <!-- Password Change Section -->
        <div class="settings-card">
          <div class="card-header">
            <div class="card-header-content">
              <i class="pi pi-lock card-icon"></i>
              <h3 class="card-title">Cambiar Contraseña</h3>
            </div>
          </div>
          <div class="card-body">
            <div class="password-form">
              <div class="input-group">
                <FormInputField name="newPassword" label="Nueva Contraseña" initialValue="" :className="className">
                  <template #input="{ field }">
                    <InputText v-bind="field" inputId="newPassword" type="password" class="password-input" />
                  </template>
                </FormInputField>
              </div>

              <div class="input-group">
                <FormInputField name="confirmPassword" label="Confirmar Contraseña" initialValue="" :className="className">
                  <template #input="{ field }">
                    <InputText v-bind="field" inputId="confirmPassword" type="password" class="password-input" />
                  </template>
                </FormInputField>
              </div>
              
              <div class="password-actions">
                <button class="save-password-btn" type="button">
                  <i class="pi pi-check"></i>
                  <span>Guardar Nueva Contraseña</span>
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

const userStore = useUserStore();

const { firstName, lastName, email, address, postalCode, cityName, stateName } = storeToRefs(userStore);

// Plan status state
const planStatus = ref({ has_plan: false })
const planStatusLoading = ref(false)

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

onMounted(() => {
  fetchPlanStatus()
})
</script>

<style lang="scss" scoped>
/* Main Container */
.user-settings-container {
  min-height: 100vh;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
}

.settings-background {
  min-height: 100vh;
  padding: 2rem;
}

.settings-content {
  max-width: 800px;
  margin: 0 auto;
}

/* Header Section */
.settings-header {
  text-align: center;
  margin-bottom: 3rem;
  color: white;
  animation: fadeInDown 0.8s ease-out;
}

.header-content {
  max-width: 500px;
  margin: 0 auto;
}

.header-icon {
  font-size: 4rem;
  color: $highlight-primary;
  margin-bottom: 1.5rem;
  text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
}

.settings-title {
  font-size: 2.5rem;
  font-weight: 800;
  margin-bottom: 1rem;
  text-shadow: 0 2px 20px rgba(0, 0, 0, 0.2);
}

.settings-subtitle {
  font-size: 1.2rem;
  opacity: 0.9;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Settings Body */
.settings-body {
  animation: fadeInUp 0.8s ease-out;
}

/* Card Styling */
.settings-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 15px 60px rgba(0, 0, 0, 0.1);
  margin-bottom: 2rem;
  overflow: hidden;
  border: 1px solid rgba(50, 145, 161, 0.1);
  transition: transform 0.3s ease, box-shadow 0.3s ease;
}

.settings-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 20px 80px rgba(0, 0, 0, 0.15);
}

.card-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  padding: 1.5rem 2rem;
  position: relative;
  overflow: hidden;
}

.card-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="lines" width="20" height="20" patternUnits="userSpaceOnUse"><path d="M 0 20 L 20 0 M -5 5 L 5 -5 M 15 25 L 25 15" stroke="rgba(255,255,255,0.1)" stroke-width="1"/></pattern></defs><rect width="100" height="100" fill="url(%23lines)"/></svg>');
  opacity: 0.3;
}

.card-header-content {
  display: flex;
  align-items: center;
  position: relative;
  z-index: 1;
}

.card-icon {
  font-size: 1.5rem;
  margin-right: 1rem;
  color: $highlight-primary;
}

.card-title {
  font-size: 1.25rem;
  font-weight: 600;
  margin: 0;
}

.card-body {
  padding: 2rem;
}

/* Information Grid */
.info-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 1.5rem;
}

.info-item {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 1.5rem;
  border: 1px solid #e9ecef;
  transition: all 0.3s ease;
}

.info-item:hover {
  background: #e9ecef;
  transform: translateY(-2px);
}

.info-item.full-width {
  grid-column: 1 / -1;
}

.info-label {
  display: flex;
  align-items: center;
  font-weight: 600;
  color: #495057;
  margin-bottom: 0.5rem;
  font-size: 0.9rem;
}

.info-label i {
  color: #3291a1;
  margin-right: 0.5rem;
  font-size: 1rem;
}

.info-value {
  color: #2c3e50;
  font-size: 1rem;
  font-weight: 500;
}

/* Plan Status States */
.plan-loading, .no-plan-state {
  text-align: center;
  padding: 2rem 2rem;
}

.loading-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
}

.loading-icon {
  font-size: 2rem;
  color: #3291a1;
}

.loading-text {
  color: #6c757d;
  font-size: 1.1rem;
  margin: 0;
}

.no-plan-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
}

.no-plan-icon {
  font-size: 3rem;
  color: #6c757d;
}

.no-plan-title {
  color: #495057;
  font-size: 1.25rem;
  font-weight: 600;
  margin: 0;
}

.no-plan-subtitle {
  color: #6c757d;
  font-size: 1rem;
  margin: 0;
}

/* Plan Active State */
.plan-active-state {
  padding: 1rem 0;
}

.plan-status-header {
  text-align: center;
  margin-bottom: 2rem;
}

.status-badge-container {
  margin-bottom: 1rem;
}

.status-badge {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1.5rem;
  border-radius: 50px;
  font-weight: 600;
  font-size: 1rem;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.status-badge.pending_activation {
  background: linear-gradient(135deg, #ffc107 0%, #e3a000 100%);
  color: white;
}

.status-badge.scheduled {
  background: linear-gradient(135deg, #17a2b8 0%, #117a8b 100%);
  color: white;
}

.status-badge.active {
  background: linear-gradient(135deg, #28a745 0%, #1e7e34 100%);
  color: white;
}

.status-badge.expired {
  background: linear-gradient(135deg, #dc3545 0%, #bd2130 100%);
  color: white;
}

.status-message {
  color: #6c757d;
  font-size: 1rem;
  font-style: italic;
}

/* Plan Details Grid */
.plan-details-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 1.5rem;
  margin-bottom: 2rem;
}

.plan-detail-item {
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  border-radius: 16px;
  padding: 1.5rem;
  display: flex;
  align-items: center;
  gap: 1rem;
  border: 1px solid #dee2e6;
  transition: all 0.3s ease;
}

.plan-detail-item:hover {
  background: linear-gradient(135deg, #e9ecef 0%, #dee2e6 100%);
  transform: translateY(-3px);
  box-shadow: 0 8px 25px rgba(50, 145, 161, 0.1);
}

.detail-icon {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  width: 50px;
  height: 50px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.25rem;
  flex-shrink: 0;
}

.detail-content {
  flex: 1;
}

.detail-label {
  color: #6c757d;
  font-size: 0.9rem;
  font-weight: 500;
  margin-bottom: 0.25rem;
}

.detail-value {
  color: #2c3e50;
  font-size: 1rem;
  font-weight: 600;
}

.detail-value.highlight {
  color: #3291a1;
  font-size: 1.1rem;
}

/* Actions */
.plan-actions {
  text-align: center;
}

.refresh-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  border-radius: 12px;
  padding: 0.75rem 1.5rem;
  font-size: 1rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  box-shadow: 0 4px 15px rgba(50, 145, 161, 0.3);
}

.refresh-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(50, 145, 161, 0.4);
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
}

.refresh-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
  transform: none;
}

/* Password Form */
.password-form {
  max-width: 500px;
  margin: 0 auto;
}

.input-group {
  margin-bottom: 1.5rem;
}

.password-input {
  width: 100%;
  border-radius: 12px;
  border: 2px solid #e9ecef;
  transition: all 0.3s ease;
}

.password-input:focus {
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1);
}

.password-actions {
  text-align: center;
  margin-top: 2rem;
}

.save-password-btn {
  background: linear-gradient(135deg, #28a745 0%, #1e7e34 100%);
  color: white;
  border: none;
  border-radius: 12px;
  padding: 1rem 2rem;
  font-size: 1rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  display: inline-flex;
  align-items: center;
  gap: 0.75rem;
  box-shadow: 0 4px 15px rgba(40, 167, 69, 0.3);
}

.save-password-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(40, 167, 69, 0.4);
  background: linear-gradient(135deg, #1e7e34 0%, #155724 100%);
}

/* Animations */
@keyframes fadeInDown {
  from {
    opacity: 0;
    transform: translateY(-30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Mobile Optimizations */
@media (max-width: 768px) {
  .settings-background {
    padding: 1rem;
  }
  
  .settings-title {
    font-size: 2rem;
  }
  
  .settings-subtitle {
    font-size: 1rem;
  }
  
  .card-body {
    padding: 1.5rem;
  }
  
  .info-grid {
    grid-template-columns: 1fr;
    gap: 1rem;
  }
  
  .plan-details-grid {
    grid-template-columns: 1fr;
    gap: 1rem;
  }
  
  .plan-detail-item {
    padding: 1rem;
  }
  
  .plan-loading, .no-plan-state {
    padding: 1.5rem 1rem;
  }
}
</style>
