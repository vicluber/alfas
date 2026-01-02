<template>
  <div class="external-user-dashboard">
    <div class="dashboard-container">
      <div class="dashboard-content">
        
        <!-- Dashboard Header -->
        <div class="dashboard-header">
          <div class="dashboard-header-content">
            <div class="dashboard-header-icon">
              <i class="pi pi-send"></i>
            </div>
            <h1 class="dashboard-title">Usuario Externo</h1>
            <p class="dashboard-subtitle">Identifica clientes valiosos que deberían recibir planes gratuitos</p>
          </div>
        </div>

        <!-- Main Content -->
        <div class="dashboard-body">
          
          <!-- Business Proof Submission Form -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-upload"></i>
              <h3>Enviar Comprobante de Negocio</h3>
            </div>
            <div class="modern-card-body">
              <div class="form-description">
                <p>
                  <strong>Tu función:</strong> Ayudas a expandir Alfas identificando clientes que realmente comprarán productos y deberían recibir planes gratuitos.
                </p>
                <p>
                  <strong>Proceso:</strong> Envía el email del cliente junto con un documento que compruebe que es un cliente potencial valioso 
                  (comprobante de compra, tarjeta de presentación, etc.). Nuestro equipo revisará la información y podrá asignar un plan gratuito.
                </p>
              </div>

              <BaseForm
                @submit="submitBusinessProof"
                :validation-schema="validationSchema"
                class="business-proof-form"
                :reset-on-submit="true"
              >
                <div class="form-fields">
                  <EmailField 
                    name="client_email"
                    label="Email del Cliente a Recomendar"
                    className="form-field-full"
                    placeholder="cliente@ejemplo.com"
                  />
                  
                  <div class="form-field-full location-section">
                    <h4 class="location-subtitle">Ubicación del Cliente</h4>
                    <p class="location-help">Donde vive el cliente (para distribución de ingresos)</p>
                    <Location className="form-field-full" />
                  </div>
                  
                  <div class="form-field-full destination-section">
                    <h4 class="location-subtitle">Destino del Plan</h4>
                    <p class="location-help">Donde el cliente usará el plan (ciudad de viaje)</p>
                    <DestinationSelect className="form-field-full" />
                  </div>
                  
                  <div class="form-field-full">
                    <label class="form-label">
                      Documento Comprobante <span class="required-asterisk">*</span>
                    </label>
                    <FileUploadField
                      :key="fileUploadKey"
                      folder="business_proofs"
                      @upload-success="onFileUpload"
                      @file-removed="onFileRemoved"
                    />
                    <small class="field-help">Sube un comprobante de compra, tarjeta de presentación, o cualquier documento que demuestre que es un cliente valioso</small>
                  </div>
                </div>
                
                <div class="form-actions">
                  <button
                    type="submit"
                    :disabled="isLoading || !uploadedFile"
                    class="btn-primary submit-btn"
                  >
                    <i class="pi pi-send"></i>
                    <span>{{ isLoading ? 'Enviando...' : 'Enviar Comprobante' }}</span>
                    <i v-if="isLoading" class="pi pi-spin pi-spinner ml-2"></i>
                  </button>
                </div>
              </BaseForm>
            </div>
          </div>

          <!--
            TODO: FEATURE TO IMPLEMENT - Submission History (Historial de Envíos)

            PROBLEM: Business proof submissions are NOT tracked in the database
            - When external user submits proof, only File record is created
            - No tracking of which external user submitted which proof
            - No status tracking (pending/reviewed/contacted/rejected)
            - No link from external user to their submissions

            SOLUTION NEEDED:
            1. Create business_proof_submissions table with fields:
               - id, external_user_id, client_email, file_id, status, created_at, updated_at
            2. Create API endpoint to retrieve submissions for logged-in external user
            3. Update BusinessProofController::submit() to create submission record
            4. Uncomment this section and implement proper data loading

            Current code below adds temporary browser-only entries that disappear on reload.
          -->
          <!-- <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-history"></i>
              <h3>Historial de Envíos</h3>
            </div>
            <div class="modern-card-body">
              <div v-if="submissions.length === 0" class="empty-state">
                <i class="pi pi-inbox"></i>
                <p>No has enviado comprobantes aún</p>
                <small>Tus envíos aparecerán aquí después de completar el formulario</small>
              </div>

              <div v-else class="submissions-list">
                <div
                  v-for="submission in submissions"
                  :key="submission.id"
                  class="submission-item"
                >
                  <div class="submission-info">
                    <div class="submission-email">
                      <i class="pi pi-envelope"></i>
                      <span>{{ submission.client_email }}</span>
                    </div>
                    <div class="submission-date">
                      <i class="pi pi-calendar"></i>
                      <span>{{ formatDate(submission.created_at) }}</span>
                    </div>
                  </div>
                  <div class="submission-status">
                    <span class="status-badge" :class="submission.status">
                      {{ getStatusLabel(submission.status) }}
                    </span>
                  </div>
                </div>
              </div>
            </div>
          </div> -->

        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useToast } from 'primevue/usetoast'
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, FileUploadField, Location, DestinationSelect } from '@/js/components/common/form-fields'
import api from '@/js/services/api'

const toast = useToast()
const isLoading = ref(false)
const submissions = ref([])
const uploadedFile = ref(null)
const fileUploadKey = ref(0) // Key to force FileUploadField reset

const validationSchema = yup.object({
  client_email: yup.string().email('Email no es válido').required('El email del cliente es obligatorio'),
  state: yup.mixed().required('Debe seleccionar una provincia'),
  city: yup.mixed().required('Debe seleccionar una ciudad'),
  destination: yup.mixed().required('Debe seleccionar un destino')
})

const onFileUpload = (fileData) => {
  console.log('File uploaded:', fileData)
  uploadedFile.value = fileData
}

const onFileRemoved = () => {
  uploadedFile.value = null
}

const submitBusinessProof = async (formValues) => {
  if (isLoading.value) return
  
  // Validate all required fields (except neighborhood which is optional)
  const validationErrors = []
  
  if (!formValues.client_email) {
    validationErrors.push('El email del cliente es obligatorio.')
  }
  
  if (!formValues.state?.id) {
    validationErrors.push('La provincia es obligatoria.')
  }
  
  if (!formValues.city?.id) {
    validationErrors.push('La ciudad es obligatoria.')
  }
  
  if (!formValues.destination?.id) {
    validationErrors.push('El destino del plan es obligatorio.')
  }
  
  if (!uploadedFile.value) {
    validationErrors.push('El documento comprobante es obligatorio.')
  }
  
  if (validationErrors.length > 0) {
    toast.add({
      severity: 'error',
      summary: 'Campos obligatorios',
      detail: validationErrors.join(' '),
      life: 6000
    })
    return
  }
  
  isLoading.value = true
  
  try {
    console.log('Uploaded file data:', uploadedFile.value)
    const submitData = {
      client_email: formValues.client_email,
      file: uploadedFile.value,
      state_id: formValues.state?.id,
      city_id: formValues.city?.id,
      neighborhood_id: formValues.neighborhood?.id,
      destination_city_id: formValues.destination?.id,
      destination_neighborhood_id: formValues.destination_neighborhood?.id
    }
    console.log('Submit data:', submitData)
    
    const response = await api.submitBusinessProof(submitData)

    // Clear the uploaded file and reset the FileUploadField component
    uploadedFile.value = null
    fileUploadKey.value++ // Force FileUploadField to reset by changing key

    toast.add({
      severity: 'success',
      summary: 'Comprobante Enviado',
      detail: `Hemos recibido tu recomendación para ${formValues.client_email}. Nuestro equipo la revisará pronto.`,
      life: 5000
    })

    // TODO: Remove this when proper submission tracking is implemented
    // Add to local submissions list (browser-only, disappears on reload)
    // submissions.value.unshift({
    //   id: Date.now(), // Temporary ID
    //   client_email: formValues.client_email,
    //   status: 'pending',
    //   created_at: new Date().toISOString()
    // })

  } catch (error) {
    console.error('Error submitting business proof:', error)
    
    const errorMessage = error.response?.data?.message || 
                        'Error al enviar el comprobante. Por favor intenta nuevamente.'
    
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: errorMessage,
      life: 5000
    })
  } finally {
    isLoading.value = false
  }
}

const getStatusLabel = (status) => {
  const labels = {
    'pending': 'Pendiente',
    'reviewed': 'Revisado', 
    'contacted': 'Contactado',
    'rejected': 'Rechazado'
  }
  return labels[status] || status
}

const formatDate = (dateString) => {
  return new Date(dateString).toLocaleDateString('es-ES', {
    year: 'numeric',
    month: 'short', 
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  })
}

// Load submission history on mount
onMounted(async () => {
  // TODO: Implement API call to get submission history
  // For now, keeping empty array
})
</script>

<style lang="scss" scoped>
.external-user-dashboard {
  min-height: 100vh;
}

.form-description {
  background: #f8f9fa;
  border-radius: 8px;
  padding: 1.5rem;
  margin-bottom: 2rem;
  border-left: 4px solid #3291a1;
  
  p {
    margin-bottom: 1rem;
    line-height: 1.6;
    
    &:last-child {
      margin-bottom: 0;
    }
  }
  
  strong {
    color: #2c3e50;
  }
}

.business-proof-form {
  .form-fields {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1.5rem;
    margin-bottom: 2rem;
  }
  
  .form-field-full {
    grid-column: 1 / -1;
  }
  
  .form-field-half {
    grid-column: span 1;
  }

  .form-actions {
    display: flex;
    justify-content: flex-end;
  }
}

.submit-btn {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.875rem 1.5rem;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  border-radius: 8px;
  font-weight: 600;
  transition: all 0.3s ease;
  cursor: pointer;
  min-width: 180px;
  justify-content: center;
}

.submit-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
}

.submit-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
  transform: none;
}

.empty-state {
  text-align: center;
  padding: 3rem 1rem;
  color: #6c757d;
  
  i {
    font-size: 3rem;
    margin-bottom: 1rem;
    color: #dee2e6;
  }
  
  p {
    font-size: 1.1rem;
    margin-bottom: 0.5rem;
  }
  
  small {
    font-size: 0.9rem;
  }
}

.submissions-list {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.submission-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 1rem;
  background: #f8f9fa;
  border-radius: 8px;
  border: 1px solid #e9ecef;
}

.submission-info {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.submission-email, .submission-date {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  
  i {
    color: #6c757d;
  }
}

.submission-email {
  font-weight: 600;
  color: #2c3e50;
}

.submission-date {
  font-size: 0.9rem;
  color: #6c757d;
}

.status-badge {
  padding: 0.25rem 0.75rem;
  border-radius: 20px;
  font-size: 0.85rem;
  font-weight: 600;
  
  &.pending {
    background: #fff3cd;
    color: #856404;
  }
  
  &.reviewed {
    background: #d4edda;
    color: #155724;
  }
  
  &.contacted {
    background: #d1ecf1;
    color: #0c5460;
  }
  
  &.rejected {
    background: #f8d7da;
    color: #721c24;
  }
}

:deep(.form-field-full) {
  width: 100%;
}

.form-label {
  font-weight: 600;
  color: #2c3e50;
  margin-bottom: 0.75rem;
  display: block;
}

.required-asterisk {
  color: #ef4444;
}

.field-help {
  color: #6c757d;
  font-size: 0.875rem;
  margin-top: 0.5rem;
  display: block;
  line-height: 1.5;
}

@media (max-width: 768px) {
  .form-description {
    padding: 1rem;
  }
  
  .submission-item {
    flex-direction: column;
    align-items: flex-start;
    gap: 1rem;
  }
  
  .submit-btn {
    width: 100%;
  }
}
</style>