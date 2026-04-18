<template>
  <div class="agreement-invitation-container">

      <div class="invitation-content">
        <!-- Left Side - Hero -->
        <div class="invitation-hero">
          <div class="invitation-hero-content">
            <div class="logo-container logo-container--hero">
              <img :src="logo" alt="Alfas Logo" class="logo logo--auth" />
            </div>
            <h1 class="hero-title">
              <span class="title-highlight">¡Únete</span> a Alfas!
            </h1>
            <p class="hero-subtitle">
              Sumate a ALFAS y crezcamos juntos
            </p>
          </div>
        </div>

        <!-- Right Side -->
        <div class="invitation-form-section">
          <div class="form-container">

            <!-- Loading state -->
            <div v-if="isChecking" class="checking-state">
              <i class="pi pi-spinner pi-spin"></i>
              <p>Verificando invitación...</p>
            </div>

            <!-- Existing user: simple accept -->
            <div v-else-if="userExists" class="existing-user-section">
              <div class="form-header">
                <i class="pi pi-check-circle existing-icon"></i>
                <h2 class="form-title">¡Tu convenio te espera!</h2>
                <p class="form-subtitle">Ya tenés una cuenta en Alfas. Solo hacé clic para aceptar el convenio.</p>
              </div>
              <div class="email-display">
                <i class="pi pi-envelope"></i>
                <span>{{ email }}</span>
              </div>
              <button class="submit-btn" @click="acceptAsExistingUser" :disabled="isSubmitting">
                <i class="pi pi-handshake"></i>
                <span>{{ isSubmitting ? 'Aceptando...' : 'Aceptar Convenio' }}</span>
              </button>
            </div>

            <!-- New user: full registration form -->
            <div v-else>
            <BaseForm
              @submit="showConfirmationDialog"
              :initial-values="{ email, terms: false }"
              :validation-schema="validationSchema"
              :reset-on-submit="false"
              class="invitation-form"
            >
              <!-- User Data Section -->
              <div class="form-section">
                <div class="section-header">
                  <i class="pi pi-user section-icon"></i>
                  <h3 class="section-title">Datos de Usuario</h3>
                </div>
                <div class="form-fields">
                  <EmailField className="form-field-full" disabled />
                  <div class="form-row">
                    <PasswordConfirmationField className="form-field-full" />
                  </div>
                </div>
              </div>

              <!-- Personal Data Section -->
              <div class="form-section">
                <div class="section-header">
                  <i class="pi pi-id-card section-icon"></i>
                  <h3 class="section-title">Datos Personales</h3>
                </div>
                <div class="form-fields">
                  <div class="form-row">
                    <TextField name="firstName" label="Nombre" className="form-field-half" />
                    <TextField name="lastName" label="Apellido" className="form-field-half" />
                  </div>
                  <Location className="form-field-full" />
                  <TextField name="mpAlias" label="Alias de MercadoPago" className="form-field-full" />
                </div>
              </div>

              <!-- Business Data Section -->
              <div class="form-section">
                <div class="section-header">
                  <i class="pi pi-building section-icon"></i>
                  <h3 class="section-title">Datos del Alojamiento</h3>
                </div>
                <div class="form-fields">
                  <TextField name="businessName" label="Nombre del alojamiento" className="form-field-full" />
                  <TextField name="businessAddress" label="Dirección" className="form-field-full" :required="false" />
                  <EmailField name="companyEmail" label="Email Comercial" className="form-field-full" :required="false" />
                  <TaxNumberField className="form-field-full"/>
                </div>
              </div>

              <!-- Terms Section -->
              <div class="terms-section">
                <CheckboxField name="terms" className="terms-checkbox">
                  Acepto los <a href="https://alfas.com.ar/terminos-y-condiciones.html" target="_blank" class="terms-link">términos y condiciones</a>
                </CheckboxField>
              </div>

              <button type="submit" class="submit-btn">
                <i class="pi pi-handshake"></i>
                <span>Aceptar Convenio</span>
              </button>
            </BaseForm>
            </div>

          </div>
        </div>
      </div>


    <!-- Confirmation Dialog -->
    <Dialog v-model:visible="showConfirmDialog" modal header="Confirmar Aceptación" :style="{ width: '500px' }" class="modern-dialog">
      <div class="dialog-content">
        <div class="dialog-icon">
          <i class="pi pi-question-circle"></i>
        </div>
        <p class="dialog-message">
          ¿Confirma la aceptación del convenio? Una vez aceptado, se creará su negocio y cuenta de usuario.
        </p>
      </div>
      <template #footer>
        <div class="dialog-actions">
          <Button label="Cancelar" @click="showConfirmDialog = false" severity="secondary" class="dialog-btn-secondary" />
          <Button label="Confirmar" @click="confirmAcceptance" class="dialog-btn-primary" />
        </div>
      </template>
    </Dialog>

    <!-- Error Dialog -->
    <Dialog v-model:visible="showErrorDialog" modal :closable="false" :header="errorTitle" :style="{ width: '500px' }" class="modern-dialog error-dialog">
      <div class="dialog-content">
        <div class="dialog-icon error-icon">
          <i class="pi pi-exclamation-triangle"></i>
        </div>
        <p class="dialog-message">{{ errorMessage }}</p>
      </div>
      <template #footer>
        <div class="dialog-actions">
          <Button label="Cerrar" @click="showErrorDialog = false" class="dialog-btn-primary" />
        </div>
      </template>
    </Dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import * as yup from 'yup'
import api from '@/js/services/api'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { Button, Dialog } from 'primevue'
import {
  EmailField,
  PasswordConfirmationField,
  TextField,
  Location,
  CheckboxField,
  TaxNumberField,
} from '@/js/components/common/form-fields'
import logo from '@/assets/logo.png'

// Password validation
const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/
const passwordMessage = 'La contraseña debe tener al menos 8 caracteres e incluir mayúsculas, minúsculas, números y símbolos.'

// Local validation schema
const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  password: yup.string().matches(passwordRegex, passwordMessage).required('La contraseña es obligatoria'),
  password_confirmation: yup.string().oneOf([yup.ref('password')], 'Las contraseñas no coinciden').required('Debes confirmar la contraseña'),
  firstName: yup.string().max(20, 'Máximo 20 caracteres').required('El nombre es obligatorio'),
  lastName: yup.string().max(20, 'Máximo 20 caracteres').required('El apellido es obligatorio'),
  state: yup.mixed().required('Debe seleccionar una provincia'),
  city: yup.mixed().required('Debe seleccionar una ciudad'),
  businessName: yup.string().required('El nombre del alojamiento es obligatorio'),
  businessAddress: yup.string().max(255, 'Máximo 255 caracteres').nullable(),
  companyEmail: yup.string().email('Email no es válido').nullable(),
  taxNumber: yup.string().max(20, 'Máximo 20 caracteres'),
  terms: yup.boolean().oneOf([true], 'Debes aceptar los términos y condiciones').required('Debes aceptar los términos'),
})

const route = useRoute()
const router = useRouter()
const token = route.query.token || ''
const email = route.query.email || ''
const toast = useToast()
const isChecking = ref(true)
const userExists = ref(false)
const isSubmitting = ref(false)
const showErrorDialog = ref(false)
const errorMessage = ref('')
const errorTitle = ref('')
const showConfirmDialog = ref(false)
const pendingFormValues = ref(null)

onMounted(async () => {
  try {
    const res = await api.checkAgreementInvitation({ token, email })
    userExists.value = res.data.user_exists
  } catch {
    userExists.value = false
  } finally {
    isChecking.value = false
  }
})

const acceptAsExistingUser = async () => {
  isSubmitting.value = true
  try {
    await api.acceptAgreementInvitationExisting({ token, email })
    toast.add({ severity: 'success', summary: 'Éxito', detail: '¡Convenio aceptado! Iniciá sesión para verlo.', life: 3000 })
    setTimeout(() => router.push('/login'), 1500)
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: err.response?.data?.error || 'Error al aceptar el convenio.', life: 3000 })
  } finally {
    isSubmitting.value = false
  }
}

const showConfirmationDialog = (formValues) => {
  pendingFormValues.value = formValues
  showConfirmDialog.value = true
}

const confirmAcceptance = () => {
  showConfirmDialog.value = false
  onSubmit(pendingFormValues.value)
}

const onSubmit = async (formValues) => {
  try {
    await api.acceptAgreementInvitation({
      token,
      email,
      password: formValues.password,
      password_confirmation: formValues.password_confirmation,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      city_id: formValues.city?.id,
      state_id: formValues.state?.id,
      neighborhood_id: formValues.neighborhood?.id,
      business_name: formValues.businessName,
      business_address: formValues.businessAddress || null,
      company_email: formValues.companyEmail || null,
      tax_number: formValues.taxNumber,
      mp_alias: formValues.mpAlias,
      terms: formValues.terms ? 1 : 0,
    })
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Convenio aceptado y negocio creado exitosamente', 
      life: 3000 
    })
    setTimeout(() => router.push('/verify-email'), 1500)
  } catch (err) {
    const errorData = err.response?.data
    if (errorData?.error_type === 'duplicate_email') {
      errorTitle.value = 'Ya está registrado'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else if (errorData?.error_type === 'invalid_token') {
      errorTitle.value = 'Token inválido'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else if (errorData?.error_type === 'already_accepted') {
      errorTitle.value = 'Convenio ya aceptado'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else {
      toast.add({ 
        severity: 'error', 
        summary: 'Error', 
        detail: errorData?.message || 'Error al aceptar convenio', 
        life: 3000 
      })
    }
  }
}
</script>

<style lang="scss" scoped>
/* Main Container */
.agreement-invitation-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.invitation-content {
  max-width: 1400px;
  width: 100%;
  background: white;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
  display: grid;
  grid-template-columns: 1fr 1.2fr;
  min-height: 800px;
}


/* Right Side - Form */
.invitation-form-section {
  padding: 2rem;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #fafafa;
  overflow-y: auto;
}

.form-container {
  width: 100%;
  max-width: 500px;
  animation: slideInRight 0.8s ease-out;
}

.checking-state {
  text-align: center;
  color: #6c757d;

  i {
    font-size: 2rem;
    color: #3291a1;
    margin-bottom: 1rem;
    display: block;
  }
}

.existing-user-section {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.existing-icon {
  font-size: 3rem;
  color: #3291a1;
  display: block;
  margin-bottom: 0.5rem;
}

.email-display {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  background: rgba(50, 145, 161, 0.06);
  border: 1px solid rgba(50, 145, 161, 0.2);
  border-radius: 12px;
  padding: 1rem 1.25rem;
  color: #2c3e50;
  font-size: 1rem;

  i {
    color: #3291a1;
    font-size: 1.1rem;
  }
}

.form-header {
  text-align: center;
  margin-bottom: 2rem;
}


.form-title {
  font-size: 1.75rem;
  font-weight: 700;
  color: #2c3e50;
  margin-bottom: 0.5rem;
}

.form-subtitle {
  color: #6c757d;
  font-size: 1rem;
  margin: 0;
  line-height: 1.5;
}

/* Form Sections */
.invitation-form {
  margin-bottom: 2rem;
}

.form-section {
  margin-bottom: 2rem;
  background: white;
  border-radius: 16px;
  padding: 2rem;
  box-shadow: 0 4px 20px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
}

.section-header {
  display: flex;
  align-items: center;
  margin-bottom: 1.5rem;
  padding-bottom: 1rem;
  border-bottom: 2px solid #f1f3f4;
}

.section-icon {
  color: #3291a1;
  font-size: 1.5rem;
  margin-right: 1rem;
}

.section-title {
  font-size: 1.25rem;
  font-weight: 600;
  color: #2c3e50;
  margin: 0;
}

.form-fields {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1rem;
}

/* Terms Section */
.terms-section {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 1.5rem;
  margin-bottom: 2rem;
  border: 1px solid #e9ecef;
}

.terms-checkbox {
  width: 100%;
}

.terms-link {
  color: #3291a1;
  text-decoration: none;
  font-weight: 500;
  transition: color 0.3s ease;
}

.terms-link:hover {
  color: #2c7d8c;
  text-decoration: underline;
}

/* Form Field Styling */
:deep(.form-field-full) {
  width: 100%;
}

:deep(.form-field-half) {
  width: 100%;
}

:deep(.p-inputtext),
:deep(.p-dropdown),
:deep(.p-password input) {
  border-radius: 12px;
  border: 2px solid #e5e7eb;
  transition: all 0.3s ease;
  font-size: 1rem;
  padding: 0.875rem 1rem;
}

:deep(.p-inputtext:focus),
:deep(.p-dropdown:focus),
:deep(.p-password input:focus) {
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1);
}

:deep(.p-field label) {
  font-weight: 600;
  color: #374151;
  margin-bottom: 0.5rem;
  font-size: 0.9rem;
}

:deep(.p-checkbox) {
  margin-right: 0.5rem;
}

:deep(.p-checkbox .p-checkbox-box) {
  border-radius: 6px;
  border: 2px solid #e5e7eb;
  transition: all 0.3s ease;
}

:deep(.p-checkbox:not(.p-checkbox-disabled):hover .p-checkbox-box) {
  border-color: #3291a1;
}

:deep(.p-checkbox .p-checkbox-box.p-highlight) {
  background: #3291a1;
  border-color: #3291a1;
}

/* Submit Button */
.submit-btn {
  width: 100%;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  border-radius: 16px;
  padding: 1.25rem 2rem;
  font-size: 1.1rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 8px 25px rgba(50, 145, 161, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
}

.submit-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 12px 35px rgba(50, 145, 161, 0.4);
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
}

/* Dialog Styling */
:deep(.modern-dialog .p-dialog-header) {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border-radius: 12px 12px 0 0;
}

:deep(.error-dialog .p-dialog-header) {
  background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
}

:deep(.modern-dialog .p-dialog-content) {
  padding: 2rem;
}

.dialog-content {
  text-align: center;
}

.dialog-icon {
  font-size: 3rem;
  color: #3291a1;
  margin-bottom: 1rem;
}

.dialog-icon.error-icon {
  color: #ef4444;
}

.dialog-message {
  color: #495057;
  font-size: 1rem;
  line-height: 1.6;
  margin: 0;
}

.dialog-actions {
  display: flex;
  gap: 1rem;
  justify-content: center;
}

.dialog-btn-primary {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border: none;
  border-radius: 8px;
}

.dialog-btn-secondary {
  border-radius: 8px;
}

/* Animations */
@keyframes slideInLeft {
  from {
    opacity: 0;
    transform: translateX(-50px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

@keyframes slideInRight {
  from {
    opacity: 0;
    transform: translateX(50px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

/* Mobile Layout */
@media (max-width: 1024px) {
  .invitation-content {
    grid-template-columns: 1fr;
    margin: 1rem;
    min-height: auto;
  }
  
  .invitation-form-section {
    padding: 2rem;
  }

  .form-title {
    font-size: 1.5rem;
  }
  
  .form-row {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 768px) {

  .form-section {
    padding: 1.5rem;
  }
  
  .dialog-actions {
    flex-direction: column;
  }
  
  .invitation-form-section {
    max-height: 70vh;
  }
}
</style>