<template>
  <div class="register-container">
    <div class="register-background">
      <div class="register-content">
        <!-- Left Side - Hero -->
        <div class="register-hero">
          <div class="hero-content">
            <div class="hero-icon">
              <i class="pi pi-user-plus"></i>
            </div>
            <h1 class="hero-title">¡Únete a Alfas!</h1>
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
        <div class="register-form-section">
          <div class="form-container">
            <div class="form-header">
              <div class="logo-container">
                <img :src="logo" alt="Alfas Logo" class="logo" />
              </div>
              <h2 class="form-title">Crear Cuenta</h2>
              <p class="form-subtitle">Completa la información para comenzar tu aventura</p>
            </div>

            <BaseForm @submit="showConfirmationDialog" autocomplete="off" :reset-on-submit="false" class="register-form">
              <!-- User Data Section -->
              <div class="form-section">
                <div class="section-header">
                  <i class="pi pi-user section-icon"></i>
                  <h3 class="section-title">Datos de Usuario</h3>
                </div>
                <div class="form-fields">
                  <EmailField className="form-field-full"/>
                  <div class="form-row">
                    <PasswordField className="form-field-full"/>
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
                    <FirstNameField className="form-field-half"/>
                    <LastNameField className="form-field-half"/>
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

              <button type="submit" class="submit-btn">
                <i class="pi pi-user-plus"></i>
                <span>Crear Mi Cuenta</span>
              </button>
            </BaseForm>
            
            <!-- Additional Links -->
            <div class="form-footer">
              <div class="login-link">
                <span>¿Ya tienes una cuenta?</span>
                <router-link to="/login" class="link-btn">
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
import api from '@/js/services/api';

import BaseForm from '../common/BaseForm.vue';
import { Button, Dialog } from 'primevue';
import { ref } from 'vue';

import {
  Location, PasswordField,  FirstNameField,
  LastNameField, EmailField,
  CheckboxField,
} from '@/js/components/common/form-fields';

import logo from '@/assets/logo.png';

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
      address: formValues.address,
      postal_code: formValues.postalCode,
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
/* Main Container */
.register-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.register-background {
  min-height: 100vh;
  width: 100%;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
}

.register-content {
  max-width: 1400px;
  width: 100%;
  background: white;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
  display: grid;
  grid-template-columns: 1fr 1.2fr;
  min-height: 750px;
}

/* Left Side - Hero */
.register-hero {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 3rem;
  position: relative;
  overflow: hidden;
}

.register-hero::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="register-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1.5" fill="rgba(255,255,255,0.1)"/><circle cx="5" cy="15" r="0.8" fill="rgba(255,255,255,0.05)"/></pattern></defs><rect width="100" height="100" fill="url(%23register-pattern)"/></svg>');
  opacity: 0.6;
}

.hero-content {
  text-align: center;
  position: relative;
  z-index: 1;
  animation: slideInLeft 0.8s ease-out;
}

.hero-icon {
  font-size: 4rem;
  color: $highlight-primary;
  margin-bottom: 1.5rem;
  text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
}

.hero-title {
  font-size: 2.5rem;
  font-weight: 800;
  margin-bottom: 1rem;
  text-shadow: 0 2px 20px rgba(0, 0, 0, 0.2);
}

.hero-subtitle {
  font-size: 1.2rem;
  opacity: 0.9;
  margin-bottom: 2rem;
  line-height: 1.6;
}

.hero-features {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.feature-item {
  display: flex;
  align-items: center;
  gap: 1rem;
  font-size: 1rem;
  opacity: 0.95;
}

.feature-item i {
  color: #4ade80;
  font-size: 1.2rem;
}

/* Right Side - Form */
.register-form-section {
  padding: 2rem;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #fafafa;
  overflow-y: auto;
  max-height: 100vh;
}

.form-container {
  width: 100%;
  max-width: 500px;
  animation: slideInRight 0.8s ease-out;
}

.form-header {
  text-align: center;
  margin-bottom: 2rem;
}

.logo-container {
  margin-bottom: 1.5rem;
}

.logo {
  height: 60px;
  width: auto;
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

/* Form Sections */
.register-form {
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

/* Form Footer */
.form-footer {
  text-align: center;
  padding-top: 1.5rem;
  border-top: 1px solid #e9ecef;
}

.login-link {
  color: #6c757d;
  font-size: 0.9rem;
}

.login-link span {
  margin-right: 0.5rem;
}

.link-btn {
  color: #3291a1;
  text-decoration: none;
  font-weight: 600;
  transition: color 0.3s ease;
}

.link-btn:hover {
  color: #2c7d8c;
  text-decoration: underline;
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
  .register-content {
    grid-template-columns: 1fr;
    margin: 1rem;
    min-height: auto;
  }
  
  .register-hero {
    padding: 2rem;
    min-height: 300px;
  }
  
  .hero-title {
    font-size: 2rem;
  }
  
  .hero-subtitle {
    font-size: 1rem;
  }
  
  .register-form-section {
    padding: 2rem;
    max-height: none;
  }
  
  .form-title {
    font-size: 1.75rem;
  }
  
  .form-row {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 768px) {
  .register-background {
    padding: 1rem;
  }
  
  .form-section {
    padding: 1.5rem;
  }
  
  .hero-features {
    gap: 0.75rem;
  }
  
  .dialog-actions {
    flex-direction: column;
  }
  
  .register-form-section {
    padding: 1.5rem;
  }
}
</style>