<template>
  <div class="plan-success-container">
    <div class="success-card">
      <div class="success-header">
        <i class="pi pi-check-circle success-icon"></i>
        <h1 class="success-title">{{ title }}</h1>
        <p class="success-subtitle">{{ subtitle }}</p>
      </div>

      <div class="success-content">
        <div class="info-section">
          <h3>¿Qué sigue ahora?</h3>
          <div class="steps">
            <div class="step">
              <i class="pi pi-face-smile step-icon"></i>
              <div class="step-content">
                <h4>{{ stepTitle }}</h4>
                <p>{{ stepText }}</p>
              </div>
            </div>
          </div>
        </div>

        <div class="plan-details" v-if="planData">
          <h3>Detalles de tu plan</h3>
          <div class="detail-grid">
            <div class="detail-item">
              <span class="detail-label">Destino:</span>
              <span class="detail-value">{{ planData.city?.name || 'Plan Global' }}</span>
            </div>
            <div class="detail-item">
              <span class="detail-label">Fecha de inicio:</span>
              <span class="detail-value">{{ formatDate(planData.starting_at) }}</span>
            </div>
            <div class="detail-item">
              <span class="detail-label">Fecha de fin:</span>
              <span class="detail-value">{{ formatDate(planData.ending_at) }}</span>
            </div>
            <div class="detail-item">
              <span class="detail-label">Email:</span>
              <span class="detail-value">{{ planData.user_email }}</span>
            </div>
          </div>
        </div>

        <div class="important-note">
          <i class="pi pi-info-circle"></i>
          <p>
            <strong>Importante:</strong> Si no recibes el email en los próximos minutos, 
            revisa tu carpeta de spam o correo no deseado.
          </p>
        </div>

        <div class="action-buttons">
          <Button
            v-if="!isHost"
            :label="statusButtonLabel"
            icon="pi pi-user"
            class="p-button-lg p-button-primary"
            @click="viewStatus"
          />
          <Button 
            label="Contactar soporte" 
            icon="pi pi-headphones"
            class="p-button-lg p-button-outlined"
            @click="contactSupport"
          />
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue'
import { useRouter, useRoute } from 'vue-router'
import { ref, computed, onMounted } from 'vue'
import { useToast } from 'primevue/usetoast'
import { useUserStore } from '@/js/stores/user'
import { storeToRefs } from 'pinia'

const router = useRouter()
const route = useRoute()
const toast = useToast()
const userStore = useUserStore()
const { role } = storeToRefs(userStore)

const planData = ref(null)

const isHost = computed(() => role.value === 'host_user')
const isAgency = computed(() => role.value === 'agency_user')

const title = computed(() => {
  if (isHost.value) return '¡Invitación enviada!'
  if (isAgency.value) return '¡Compra registrada!'
  return '¡Compra Exitosa!'
})

const subtitle = computed(() => {
  if (isHost.value) return 'El plan del huésped ha sido contratado correctamente'
  if (isAgency.value) return 'El plan del cliente ha sido contratado correctamente'
  return 'Tu plan ha sido adquirido correctamente'
})

const stepTitle = computed(() => {
  if (isHost.value) return 'El huésped recibirá su invitación'
  if (isAgency.value) return 'El cliente recibirá su invitación'
  return 'Disfruta tu plan'
})

const stepText = computed(() => {
  if (isHost.value) return 'Le enviaremos un email con los detalles del plan a las fechas seleccionadas'
  if (isAgency.value) return 'Le enviaremos un email con los detalles del plan a las fechas seleccionadas'
  return 'Tu plan se activará en las fechas que seleccionaste'
})

const formatDate = (dateString) => {
  if (!dateString) return '-'
  const date = new Date(dateString)
  return date.toLocaleDateString('es-ES', {
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  })
}

const viewStatus = () => {
  if (isHost.value) router.push('/host/check-agreement-status')
  else if (isAgency.value) router.push('/sales')
  else router.push('/client/user-settings')
}

const statusButtonLabel = computed(() => {
  if (isHost.value) return 'Ver convenios'
  if (isAgency.value) return 'Ver invitaciones'
  return 'Ver estado'
})

const contactSupport = () => {
  toast.add({
    severity: 'info',
    summary: 'Contactar Soporte',
    detail: 'Funcionalidad de soporte en desarrollo',
    life: 3000
  })
}

onMounted(() => {
  if (route.query.plan) {
    try {
      planData.value = JSON.parse(decodeURIComponent(route.query.plan))
    } catch (e) {
      console.warn('Could not parse plan data from query params')
    }
  }
})
</script>

<style scoped>
.plan-success-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.success-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.1);
  max-width: 600px;
  width: 100%;
  overflow: hidden;
}

.success-header {
  background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
  color: white;
  text-align: center;
  padding: 2rem 2rem;
}

.success-icon {
  font-size: 4rem;
  margin-bottom: 1rem;
}

.success-title {
  font-size: 2.5rem;
  font-weight: bold;
  margin-bottom: 0.5rem;
}

.success-subtitle {
  font-size: 1.2rem;
  opacity: 0.9;
  margin: 0;
}

.success-content {
  padding: 2.5rem;
}

.info-section {
  margin-bottom: 2.5rem;
}

.info-section h3 {
  color: #495057;
  margin-bottom: 1.5rem;
  font-size: 1.5rem;
}

.steps {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.step {
  display: flex;
  align-items: flex-start;
  gap: 1rem;
}

.step-icon {
  font-size: 1.5rem;
  color: #28a745;
  margin-top: 0.25rem;
  flex-shrink: 0;
}

.step-content h4 {
  color: #495057;
  margin-bottom: 0.5rem;
  font-size: 1.1rem;
}

.step-content p {
  color: #6c757d;
  margin: 0;
}

.plan-details {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 1.5rem;
  margin-bottom: 2rem;
}

.plan-details h3 {
  color: #495057;
  margin-bottom: 1rem;
  font-size: 1.3rem;
}

.detail-grid {
  display: grid;
  grid-template-columns: 1fr;
  gap: 0.75rem;
}

.detail-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0.5rem 0;
  border-bottom: 1px solid #e9ecef;
}

.detail-item:last-child {
  border-bottom: none;
}

.detail-label {
  font-weight: 600;
  color: #495057;
}

.detail-value {
  color: #6c757d;
  text-align: right;
}

.important-note {
  background: #e7f3ff;
  border: 1px solid #b3d9ff;
  border-radius: 8px;
  padding: 1rem;
  display: flex;
  align-items: flex-start;
  gap: 0.75rem;
  margin-bottom: 2rem;
}

.important-note i {
  color: #0066cc;
  font-size: 1.2rem;
  margin-top: 0.1rem;
  flex-shrink: 0;
}

.important-note p {
  color: #004080;
  margin: 0;
  line-height: 1.5;
}

.action-buttons {
  display: flex;
  gap: 1rem;
  justify-content: center;
  flex-wrap: wrap;
}

/* Responsive Design */
@media (max-width: 768px) {

  .success-header {
    padding: 2rem 1.5rem;
  }

  .success-icon {
    font-size: 3rem;
  }

  .success-title {
    font-size: 2rem;
  }

  .success-content {
    padding: 2rem 1.5rem;
  }

  .steps {
    gap: 1rem;
  }

  .action-buttons {
    flex-direction: column;
  }

  .detail-item {
    flex-direction: column;
    align-items: flex-start;
    gap: 0.25rem;
  }

  .detail-value {
    text-align: left;
  }
}
</style>
