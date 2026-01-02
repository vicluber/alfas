<template>
  <div class="register-page-wrapper">
    <div class="auth-container">
        <div class="auth-content auth-content--register">
          <!-- Left Side - Hero -->
          <div class="auth-hero">
            <div class="auth-hero-content">
              <div class="logo-container logo-container--hero">
                <img :src="logo" alt="Alfas Logo" class="logo logo--auth" />
              </div>
              <h1 class="hero-title">
                <span class="title-highlight">¡Únete</span> a Alfas
              </h1>
              <p class="hero-subtitle">
                Crea tu cuenta y descubre un mundo de descuentos exclusivos y experiencias únicas
              </p>
              <div class="hero-features">
                <div class="feature-item">
                  <i class="pi pi-check-circle"></i>
                  <span>Registro rápido y sencillo</span>
                </div>
                <div class="feature-item">
                  <i class="pi pi-check-circle"></i>
                  <span>Acceso a ofertas exclusivas</span>
                </div>
                <div class="feature-item">
                  <i class="pi pi-check-circle"></i>
                  <span>Comunidad global de viajeros</span>
                </div>
              </div>
            </div>
          </div>

          <!-- Right Side - Form -->
          <div class="auth-form-section auth-form-section--register">
            <div class="auth-form-container auth-form-container--register">
              <div class="form-header">
                <h2 class="form-title">Crear Cuenta</h2>
                <p class="form-subtitle">Completa la información para comenzar tu aventura</p>
              </div>

              <BaseForm @submit="showConfirmationDialog" autocomplete="off" :initial-values="{ terms: false }" :validation-schema="validationSchema" :reset-on-submit="false" class="register-form">
                <!-- User Data Section -->
                <div class="form-section">
                  <div class="section-header">
                    <i class="pi pi-user section-icon"></i>
                    <h3 class="section-title">Datos de Usuario</h3>
                  </div>
                  <div class="form-fields">
                    <EmailField className="form-field-full"/>
                    <div class="form-row">
                      <PasswordConfirmationField className="form-field-full"/>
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
                      <TextField name="firstName" label="Nombre" className="form-field-half"/>
                      <TextField name="lastName" label="Apellido" className="form-field-half"/>
                    </div>
                    <Location className="form-field-full"/>
                  </div>
                </div>

                <!-- Terms Section -->
                <div class="terms-section">
                  <CheckboxField name="terms" className="terms-checkbox">
                    Acepto los <a href="https://alfas.com.ar/terminos-y-condiciones.html" target="_blank" class="terms-link">términos y condiciones</a>
                  </CheckboxField>
                </div>

                <button type="submit" class="btn-primary">
                  <i class="pi pi-user-plus"></i>
                  <span>Crear Mi Cuenta</span>
                </button>
              </BaseForm>
              
              <!-- Additional Links -->
              <div class="form-footer">
                <div class="login-link">
                  <span>¿Ya tienes una cuenta?</span>
                  <router-link to="/login" class="link-primary">
                    Iniciar Sesión
                  </router-link>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

    <!-- Confirmation Dialog -->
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

      <!-- Error Dialog -->
      <Dialog v-model:visible="showErrorDialog" modal :closable="false" header="Ya está registrado" :style="{ width: '500px' }" class="modern-dialog error-dialog">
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

import { useToast } from 'primevue/usetoast';
import { useRouter } from 'vue-router';
import * as yup from 'yup'
import api from '@/js/services/api';

import BaseForm from '../common/BaseForm.vue';
import { Button, Dialog } from 'primevue';
import { ref } from 'vue';

import {
  Location, PasswordConfirmationField, TextField,
  EmailField,
  CheckboxField,
} from '@/js/components/common/form-fields';

import logo from '@/assets/logo.png';

// Password validation
const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/
const passwordMessage = 'La contraseña debe tener al menos 8 caracteres e incluir mayúsculas, minúsculas, números y símbolos.'

// Local validation schema - ONLY fields in this form
const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  password: yup.string().matches(passwordRegex, passwordMessage).required('La contraseña es obligatoria'),
  password_confirmation: yup.string().oneOf([yup.ref('password')], 'Las contraseñas no coinciden').required('Debes confirmar la contraseña'),
  firstName: yup.string().max(20, 'Máximo 20 caracteres').required('El nombre es obligatorio'),
  lastName: yup.string().max(20, 'Máximo 20 caracteres').required('El apellido es obligatorio'),
  state: yup.mixed().required('Debe seleccionar una provincia'),
  city: yup.mixed().required('Debe seleccionar una ciudad'),
  terms: yup.boolean().oneOf([true], 'Debes aceptar los términos y condiciones').required('Debes aceptar los términos'),
})

const toast = useToast();
const router = useRouter();

const showConfirmDialog = ref(false);
const showErrorDialog = ref(false);
const errorMessage = ref('');
const pendingFormValues = ref(null);

const showConfirmationDialog = (formValues) => {
  pendingFormValues.value = formValues;
  showConfirmDialog.value = true;
};

const confirmRegistration = () => {
  showConfirmDialog.value = false;
  onFormSubmit(pendingFormValues.value);
};

const onFormSubmit = async (formValues) => {
  try {
    const requestValues = {
      email: formValues.email,
      password: formValues.password,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      state_id: formValues.state ? formValues.state.id : null,
      city_id: formValues.city ? formValues.city.id : null,
      neighborhood_id: formValues.neighborhood ? formValues.neighborhood.id : null,
      terms: formValues.terms ? 1 : 0,
    }

    const response = await api.register(requestValues);

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Te enviamos un correo de confirmación.',
      life: 3000,
    });
    setTimeout(() => router.push('/verify-email'), 1500);
  }
  catch (err) {
    const errorData = err.response?.data
    if (errorData?.message && errorData.message.includes('email')) {
      errorMessage.value = 'El email ya está registrado en el sistema. Por favor usa un email diferente o contacta soporte si crees que es un error.';
      showErrorDialog.value = true;
    } else {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: errorData?.message || 'Error al registrar',
        life: 3000,
      });
    }
  }

};
</script>

<style lang="scss" scoped>
// Component-specific styles only
.register-page-wrapper {
  // No styling needed - this is just a wrapper for transitions
}

.terms-section {
  background: $background-light;
  border-radius: $radius-md;
  padding: $spacing-2xl;
  margin-bottom: $spacing-3xl;
  border: 1px solid $border-medium;
}

.terms-checkbox {
  width: 100%;
}

.terms-link {
  color: $brand-primary;
  text-decoration: none;
  font-weight: $font-weight-medium;
  transition: $transition-normal;
}

.terms-link:hover {
  color: $brand-secondary;
  text-decoration: underline;
}

.form-fields {
  display: flex;
  flex-direction: column;
  gap: $spacing-2xl;
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: $spacing-lg;
}

.login-link {
  color: $text-muted;
  font-size: $font-size-sm;
  text-align: center;
  padding-top: $spacing-2xl;
  border-top: 1px solid $border-medium;
}

.login-link span {
  margin-right: $spacing-sm;
}

// PrimeVue form field overrides
:deep(.form-field-full) {
  width: 100%;
}

:deep(.form-field-half) {
  width: 100%;
}

:deep(.p-inputtext),
:deep(.p-dropdown),
:deep(.p-password input) {
  border-radius: $radius-md;
  border: 2px solid $border-light;
  transition: $transition-all;
  font-size: $font-size-md;
  padding: $spacing-lg;
}

:deep(.p-inputtext:focus),
:deep(.p-dropdown:focus),
:deep(.p-password input:focus) {
  border-color: $brand-primary;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1);
}

:deep(.p-field label) {
  font-weight: $font-weight-semibold;
  color: #374151;
  margin-bottom: $spacing-sm;
  font-size: $font-size-sm;
}

:deep(.p-checkbox) {
  margin-right: $spacing-sm;
}

:deep(.p-checkbox .p-checkbox-box) {
  border-radius: 6px;
  border: 2px solid $border-light;
  transition: $transition-all;
}

:deep(.p-checkbox:not(.p-checkbox-disabled):hover .p-checkbox-box) {
  border-color: $brand-primary;
}

:deep(.p-checkbox .p-checkbox-box.p-highlight) {
  background: $brand-primary;
  border-color: $brand-primary;
}

// Dialog styling
:deep(.modern-dialog .p-dialog-header) {
  background: linear-gradient(135deg, $brand-primary 0%, $brand-secondary 100%);
  color: $white;
  border-radius: $radius-md $radius-md 0 0;
}

:deep(.error-dialog .p-dialog-header) {
  background: linear-gradient(135deg, $error 0%, $error-dark 100%);
}

:deep(.modern-dialog .p-dialog-content) {
  padding: $spacing-3xl;
}

.dialog-content {
  text-align: center;
}

.dialog-icon {
  font-size: $font-size-4xl;
  color: $brand-primary;
  margin-bottom: $spacing-lg;
}

.dialog-icon.error-icon {
  color: $error;
}

.dialog-message {
  color: $text-secondary;
  font-size: $font-size-md;
  line-height: $line-height-relaxed;
  margin: 0;
}

.dialog-actions {
  display: flex;
  gap: $spacing-lg;
  justify-content: center;
}

.dialog-btn-primary {
  background: linear-gradient(135deg, $brand-primary 0%, $brand-secondary 100%);
  border: none;
  border-radius: $radius-sm;
}

.dialog-btn-secondary {
  border-radius: $radius-sm;
}

// Responsive overrides
@media (max-width: $breakpoint-lg) {
  .form-row {
    grid-template-columns: 1fr;
  }
}

@media (max-width: $breakpoint-md) {
  .form-section {
    padding: $spacing-2xl;
  }
  
  .dialog-actions {
    flex-direction: column;
  }
}
</style>