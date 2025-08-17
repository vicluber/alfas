<template>
<div class="d-flex justify-content-center align-items-center" style="min-height: 100vh; padding: 2rem 0;">
    <div class="w-100" style="max-width: 600px;">
      <h2 class="mb-4">Configuración de Perfil</h2>
      
      <!-- User Information Section -->
      <div class="card mb-4">
        <div class="card-header">
          <h5 class="mb-0">Información Personal</h5>
        </div>
        <div class="card-body">
          <div class="row mb-3">
            <div class="col-md-6">
              <label class="form-label fw-bold">Nombre:</label>
              <p class="mb-0">{{ firstName || 'No especificado' }}</p>
            </div>
            <div class="col-md-6">
              <label class="form-label fw-bold">Apellido:</label>
              <p class="mb-0">{{ lastName || 'No especificado' }}</p>
            </div>
          </div>
          
          <div class="row mb-3">
            <div class="col-12">
              <label class="form-label fw-bold">Correo electrónico:</label>
              <p class="mb-0">{{ email || 'No especificado' }}</p>
            </div>
          </div>
          
          <div class="row mb-3">
            <div class="col-md-8">
              <label class="form-label fw-bold">Dirección:</label>
              <p class="mb-0">{{ address || 'No especificada' }}</p>
            </div>
            <div class="col-md-4">
              <label class="form-label fw-bold">Código Postal:</label>
              <p class="mb-0">{{ postalCode || 'No especificado' }}</p>
            </div>
          </div>
          
          <div class="row mb-3">
            <div class="col-md-6">
              <label class="form-label fw-bold">Provincia:</label>
              <p class="mb-0">{{ stateName || 'No especificada' }}</p>
            </div>
            <div class="col-md-6">
              <label class="form-label fw-bold">Ciudad:</label>
              <p class="mb-0">{{ cityName || 'No especificada' }}</p>
            </div>
          </div>
        </div>
      </div>

      <!-- Plan Status Section -->
      <div class="card mb-4">
        <div class="card-header">
          <h5 class="mb-0">Estado del Plan</h5>
        </div>
        <div class="card-body">
          <div v-if="planStatusLoading" class="text-center py-3">
            <i class="pi pi-spinner pi-spin" style="font-size: 1.5rem;"></i>
            <p class="mt-2">Verificando estado del plan...</p>
          </div>
          
          <div v-else-if="!planStatus.has_plan" class="text-center py-3">
            <i class="pi pi-info-circle" style="font-size: 2rem; color: #6c757d;"></i>
            <p class="mt-2 text-muted">No tienes ningún plan activo</p>
            <small class="text-muted">Adquiere un plan para acceder a descuentos exclusivos</small>
          </div>
          
          <div v-else class="plan-status-info">
            <div class="row mb-3">
              <div class="col-md-6">
                <label class="form-label fw-bold">Estado:</label>
                <div class="d-flex align-items-center">
                  <span 
                    :class="getStatusClass(planStatus.status)" 
                    class="badge me-2"
                  >
                    {{ getStatusText(planStatus.status) }}
                  </span>
                  <i 
                    :class="getStatusIcon(planStatus.status)"
                    :style="{ color: getStatusColor(planStatus.status) }"
                  ></i>
                </div>
                <small class="text-muted">{{ planStatus.status_message }}</small>
              </div>
              <div class="col-md-6" v-if="planStatus.days_remaining !== null">
                <label class="form-label fw-bold">Días restantes:</label>
                <p class="mb-0">{{ planStatus.days_remaining }} días</p>
              </div>
            </div>
            
            <div class="row mb-3">
              <div class="col-md-6">
                <label class="form-label fw-bold">Destino:</label>
                <p class="mb-0">{{ planStatus.plan.city?.name || 'Plan Global' }}</p>
              </div>
              <div class="col-md-6">
                <label class="form-label fw-bold">Precio pagado:</label>
                <p class="mb-0">${{ planStatus.plan.invoice?.total_price || 'N/A' }}</p>
              </div>
            </div>
            
            <div class="row">
              <div class="col-md-6">
                <label class="form-label fw-bold">Fecha de inicio:</label>
                <p class="mb-0">{{ formatDate(planStatus.plan.starting_date) }}</p>
              </div>
              <div class="col-md-6">
                <label class="form-label fw-bold">Fecha de fin:</label>
                <p class="mb-0">{{ formatDate(planStatus.plan.ending_date) }}</p>
              </div>
            </div>
          </div>
          
          <div class="mt-3">
            <button 
              class="btn btn-outline-primary btn-sm"
              @click="refreshPlanStatus"
              :disabled="planStatusLoading"
            >
              <i class="pi pi-refresh" :class="{ 'pi-spin': planStatusLoading }"></i>
              Actualizar estado
            </button>
          </div>
        </div>
      </div>

      <!-- Password Change Section -->
      <div class="card">
        <div class="card-header">
          <h5 class="mb-0">Cambiar Contraseña</h5>
        </div>
        <div class="card-body">
          <FormInputField name="newPassword" label="Nueva Contraseña" initialValue="" :className="className">
            <template #input="{ field }">
              <InputText v-bind="field" inputId="newPassword" type="password" class="w-100" />
            </template>
          </FormInputField>

          <FormInputField name="confirmPassword" label="Confirmar Contraseña" initialValue="" :className="className">
            <template #input="{ field }">
              <InputText v-bind="field" inputId="confirmPassword" type="password" class="w-100" />
            </template>
          </FormInputField>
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
