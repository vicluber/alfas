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
                <span class="title-highlight">¡Bienvenido</span> a Alfas
              </h1>
              <p class="hero-subtitle">
                Completa tu registro para formar parte de nuestra comunidad
              </p>
              <div class="hero-features">
                <div class="feature-item">
                  <i class="pi pi-check-circle"></i>
                  <span>Registro por invitación</span>
                </div>
                <div class="feature-item">
                  <i class="pi pi-check-circle"></i>
                  <span>Acceso a funcionalidades especiales</span>
                </div>
                <div class="feature-item">
                  <i class="pi pi-check-circle"></i>
                  <span>Parte del ecosistema Alfas</span>
                </div>
              </div>
            </div>
          </div>

          <!-- Right Side - Form -->
          <div class="auth-form-section auth-form-section--register">
            <div class="auth-form-container auth-form-container--register">
              <div class="form-header">
                <h2 class="form-title">Completar Registro</h2>
                <p class="form-subtitle">Has sido invitado al sistema. Completa tu información para activar tu cuenta.</p>
              </div>

              <BaseForm @submit="onFormSubmit" autocomplete="off" :initial-values="{ terms: false }" :validation-schema="validationSchema" :reset-on-submit="false" class="register-form">
                <!-- Personal Data Section -->
                <div class="form-section">
                  <div class="section-header">
                    <i class="pi pi-user section-icon"></i>
                    <h3 class="section-title">Datos Personales</h3>
                  </div>
                  <div class="form-fields">
                    <div class="form-row">
                      <TextField name="firstName" label="Nombre" className="form-field-half"/>
                      <TextField name="lastName" label="Apellido" className="form-field-half"/>
                    </div>
                    <TextField name="mpAlias" label="Alias de MercadoPago (opcional)" className="form-field-full"/>
                    <PasswordConfirmationField className="form-field-full"/>
                    <Location className="form-field-full"/>
                  </div>
                </div>

                <!-- Terms Section -->
                <div class="terms-section">
                  <CheckboxField name="terms" className="terms-checkbox">
                    Acepto los <a href="https://alfas.com.ar/terminos-y-condiciones.html" target="_blank" class="terms-link">términos y condiciones</a>
                  </CheckboxField>
                </div>

                <button type="submit" class="btn-primary" :disabled="isSubmitting">
                  <i class="pi pi-user-plus"></i>
                  <span>{{ isSubmitting ? 'Registrando...' : 'Completar Registro' }}</span>
                </button>
              </BaseForm>
            </div>
          </div>
        </div>
      </div>

      <!-- Error Dialog -->
      <Dialog v-model:visible="showErrorDialog" modal :closable="false" header="Error de Registro" :style="{ width: '500px' }" class="modern-dialog error-dialog">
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
import { useRouter, useRoute } from 'vue-router';
import * as yup from 'yup'
import api from '@/js/services/api';

import BaseForm from '../common/BaseForm.vue';
import { Button, Dialog } from 'primevue';
import { ref, onMounted } from 'vue';

import {
  Location, PasswordConfirmationField, TextField,
  CheckboxField,
} from '@/js/components/common/form-fields';

import logo from '@/assets/logo.png';

// Password validation
const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/
const passwordMessage = 'La contraseña debe tener al menos 8 caracteres e incluir mayúsculas, minúsculas, números y símbolos.'

// Local validation schema - ONLY fields in this form
const validationSchema = yup.object({
  firstName: yup.string().max(20, 'Máximo 20 caracteres').required('El nombre es obligatorio'),
  lastName: yup.string().max(20, 'Máximo 20 caracteres').required('El apellido es obligatorio'),
  mpAlias: yup.string(), // Optional field
  password: yup.string().matches(passwordRegex, passwordMessage).required('La contraseña es obligatoria'),
  password_confirmation: yup.string().oneOf([yup.ref('password')], 'Las contraseñas no coinciden').required('Debes confirmar la contraseña'),
  state: yup.mixed().required('Debe seleccionar una provincia'),
  city: yup.mixed().required('Debe seleccionar una ciudad'),
  terms: yup.boolean().oneOf([true], 'Debes aceptar los términos y condiciones').required('Debes aceptar los términos'),
})

const toast = useToast();
const router = useRouter();
const route = useRoute();

const showErrorDialog = ref(false);
const errorMessage = ref('');
const isSubmitting = ref(false);

// Get invitation details from URL params
const token = ref('');
const email = ref('');
const alfaModuleId = ref('');

onMounted(() => {
  token.value = route.query.token || '';
  email.value = route.query.email || '';
  alfaModuleId.value = route.query.alfa_module_id || '';
  
  if (!token.value || !email.value) {
    errorMessage.value = 'Enlace de invitación inválido. Por favor solicita una nueva invitación.';
    showErrorDialog.value = true;
  }
});

const onFormSubmit = async (formValues) => {
  if (isSubmitting.value) return;
  
  isSubmitting.value = true;
  
  try {
    const requestValues = {
      token: token.value,
      email: email.value,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      mp_alias: formValues.mpAlias,
      password: formValues.password,
      password_confirmation: formValues.password_confirmation,
      state_id: formValues.state ? formValues.state.id : null,
      city_id: formValues.city ? formValues.city.id : null,
      neighborhood_id: formValues.neighborhood ? formValues.neighborhood.id : null,
      alfa_module_id: alfaModuleId.value,
      terms: formValues.terms ? 1 : 0,
    }

    const response = await api.acceptInvitation(requestValues);

    toast.add({
      severity: 'success',
      summary: 'Registro Exitoso',
      detail: 'Tu cuenta ha sido creada correctamente. Te enviamos un correo de verificación.',
      life: 3000,
    });
    
    setTimeout(() => router.push('/verify-email'), 1500);
  }
  catch (err) {
    console.error('Registration error:', err);
    const errorData = err.response?.data;
    
    if (errorData?.error_type === 'invalid_invitation') {
      errorMessage.value = 'La invitación no es válida o ha expirado. Por favor solicita una nueva invitación.';
    } else if (errorData?.error_type === 'invitation_used') {
      errorMessage.value = 'Esta invitación ya ha sido utilizada. Si necesitas ayuda, contacta al administrador.';
    } else if (errorData?.error_type === 'duplicate_email') {
      errorMessage.value = 'El email ya está registrado en el sistema. Por favor usa un email diferente o contacta soporte.';
    } else {
      errorMessage.value = errorData?.message || 'Error al registrar. Por favor intenta nuevamente.';
    }
    
    showErrorDialog.value = true;
  } finally {
    isSubmitting.value = false;
  }
};
</script>

<style lang="scss" scoped>
// Use same styles as Register.vue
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

// Responsive overrides
@media (max-width: $breakpoint-lg) {
  .form-row {
    grid-template-columns: 1fr;
  }
}
</style>
