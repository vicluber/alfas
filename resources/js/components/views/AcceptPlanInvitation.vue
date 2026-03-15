<template>
  <div class="plan-invitation-container">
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
            Crea tu cuenta y descubre un mundo de descuentos exclusivos y experiencias únicas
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
              <h2 class="form-title">¡Tu plan te espera!</h2>
              <p class="form-subtitle">Ya tenés una cuenta en Alfas. Solo hacé clic para activar tu plan.</p>
            </div>
            <div class="email-display">
              <i class="pi pi-envelope"></i>
              <span>{{ email }}</span>
            </div>
            <button class="submit-btn" @click="acceptAsExistingUser" :disabled="isSubmitting">
              <i class="pi pi-bolt"></i>
              <span>{{ isSubmitting ? 'Activando...' : 'Activar Mi Plan' }}</span>
            </button>
          </div>

          <!-- New user: full registration form -->
          <div v-else>
            <div class="form-header">
              <h2 class="form-title">Aceptar Invitación</h2>
              <p class="form-subtitle">Completa tu información para activar tu plan</p>
            </div>

            <BaseForm @submit="showConfirmationDialog" autocomplete="off" :initial-values="{ email }" :validation-schema="validationSchema" :reset-on-submit="false" class="invitation-form">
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
                </div>
              </div>

              <button type="submit" class="submit-btn">
                <i class="pi pi-check"></i>
                <span>Activar Mi Plan</span>
              </button>
            </BaseForm>
          </div>

        </div>
      </div>
    </div>

    <!-- Confirmation Dialog (new user only) -->
    <Dialog v-model:visible="showConfirmDialog" modal header="Confirmar Registro" :style="{ width: '500px' }" class="modern-dialog">
      <div class="dialog-content">
        <div class="dialog-icon">
          <i class="pi pi-question-circle"></i>
        </div>
        <p class="dialog-message">
          ¿Continuar? Algunos datos son permanentes. Verifique la información cuidadosamente antes de registrarse.
        </p>
      </div>
      <template #footer>
        <div class="dialog-actions">
          <Button label="Cancelar" @click="showConfirmDialog = false" severity="secondary" class="dialog-btn-secondary" />
          <Button label="Confirmar" @click="confirmRegistration" class="dialog-btn-primary" />
        </div>
      </template>
    </Dialog>
  </div>
</template>

<script setup>
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import * as yup from 'yup'
import api from '@/js/services/api'

import BaseForm from '../common/BaseForm.vue'
import { Button, Dialog } from 'primevue'
import { ref, onMounted } from 'vue'

import {
  EmailField,
  PasswordConfirmationField,
  TextField,
  Location,
} from '@/js/components/common/form-fields'

import logo from '@/assets/logo.png'

const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/
const passwordMessage = 'La contraseña debe tener al menos 8 caracteres e incluir mayúsculas, minúsculas, números y símbolos.'

const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  password: yup.string().matches(passwordRegex, passwordMessage).required('La contraseña es obligatoria'),
  password_confirmation: yup.string().oneOf([yup.ref('password')], 'Las contraseñas no coinciden').required('Debes confirmar la contraseña'),
  firstName: yup.string().max(20, 'Máximo 20 caracteres').required('El nombre es obligatorio'),
  lastName: yup.string().max(20, 'Máximo 20 caracteres').required('El apellido es obligatorio'),
  state: yup.mixed().required('Debe seleccionar una provincia'),
  city: yup.mixed().required('Debe seleccionar una ciudad'),
})

const route = useRoute()
const router = useRouter()

const token = route.query.token || ''
const email = route.query.email || ''

const toast = useToast()
const isChecking = ref(true)
const userExists = ref(false)
const isSubmitting = ref(false)
const showConfirmDialog = ref(false)
const pendingFormValues = ref(null)

onMounted(async () => {
  try {
    const res = await api.checkPlanInvitation({ token, email })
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
    await api.acceptPlanInvitationExisting({ token, email })
    toast.add({ severity: 'success', summary: 'Éxito', detail: '¡Tu plan fue activado! Iniciá sesión para usarlo.', life: 3000 })
    setTimeout(() => router.push('/login'), 1500)
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: err.response?.data?.message || 'Error al activar el plan.', life: 3000 })
  } finally {
    isSubmitting.value = false
  }
}

const showConfirmationDialog = (formValues) => {
  pendingFormValues.value = formValues
  showConfirmDialog.value = true
}

const confirmRegistration = () => {
  showConfirmDialog.value = false
  onFormSubmit(pendingFormValues.value)
}

const onFormSubmit = async (formValues) => {
  try {
    await api.acceptPlanInvitation({
      token,
      email,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      city_id: formValues.city?.id,
      state_id: formValues.state?.id,
      neighborhood_id: formValues.neighborhood?.id,
      password: formValues.password,
      password_confirmation: formValues.password_confirmation,
    })

    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Plan activado. Te enviamos un correo de confirmación.', life: 3000 })
    setTimeout(() => router.push('/verify-email'), 1500)
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: err.response?.data?.message || 'Error al activar el plan.', life: 3000 })
  }
}
</script>

<style lang="scss" scoped>
.plan-invitation-container {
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
  min-height: 700px;
}

.invitation-form-section {
  padding: 2rem;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #fafafa;
}

.form-container {
  width: 100%;
  max-width: 500px;
  animation: slideInRight 0.8s ease-out;
}

/* Checking state */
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

/* Existing user section */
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
  font-size: 2rem;
  font-weight: 700;
  color: #2c3e50;
  margin-bottom: 0.5rem;
}

.form-subtitle {
  color: #6c757d;
  font-size: 1rem;
  margin: 0;
}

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

:deep(.form-field-full) { width: 100%; }
:deep(.form-field-half) { width: 100%; }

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

  &:hover:not(:disabled) {
    transform: translateY(-2px);
    box-shadow: 0 12px 35px rgba(50, 145, 161, 0.4);
    background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
  }

  &:disabled {
    opacity: 0.7;
    cursor: not-allowed;
  }
}

:deep(.modern-dialog .p-dialog-header) {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border-radius: 12px 12px 0 0;
}

:deep(.modern-dialog .p-dialog-content) {
  padding: 2rem;
}

.dialog-content { text-align: center; }

.dialog-icon {
  font-size: 3rem;
  color: #3291a1;
  margin-bottom: 1rem;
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

.dialog-btn-secondary { border-radius: 8px; }

@keyframes slideInRight {
  from { opacity: 0; transform: translateX(50px); }
  to   { opacity: 1; transform: translateX(0); }
}

@media (max-width: 1024px) {
  .invitation-content {
    grid-template-columns: 1fr;
    margin: 1rem;
  }

  .invitation-form-section { padding: 2rem; }
  .form-title { font-size: 1.75rem; }
  .form-row { grid-template-columns: 1fr; }
}

@media (max-width: 768px) {
  .form-section { padding: 1.5rem; }
  .dialog-actions { flex-direction: column; }
}
</style>
