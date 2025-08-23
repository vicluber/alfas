<template>
  <div class="email-confirmation-container">
    <div class="confirmation-background">
      <div class="confirmation-content">
        <div class="confirmation-card">
          <div class="confirmation-header">
            <div class="welcome-icon">
              <i class="pi pi-check-circle"></i>
            </div>
            <div class="logo-container">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            <h1 class="welcome-title" v-if="username">¡Bienvenido/a, {{ username }}!</h1>
            <h1 class="welcome-title" v-else>¡Bienvenido a Alfas!</h1>
            <p class="welcome-subtitle">
              Tu email ha sido verificado exitosamente. Ahora establece tu contraseña para completar el registro.
            </p>
          </div>
          
          <div class="confirmation-body">
            <div class="progress-section">
              <div class="progress-steps">
                <div class="step completed">
                  <div class="step-circle">
                    <i class="pi pi-check"></i>
                  </div>
                  <span class="step-label">Email Verificado</span>
                </div>
                <div class="step-line"></div>
                <div class="step active">
                  <div class="step-circle">
                    <i class="pi pi-lock"></i>
                  </div>
                  <span class="step-label">Establecer Contraseña</span>
                </div>
                <div class="step-line"></div>
                <div class="step">
                  <div class="step-circle">
                    <i class="pi pi-sign-in"></i>
                  </div>
                  <span class="step-label">Iniciar Sesión</span>
                </div>
              </div>
            </div>
            
            <form @submit.prevent="setPassword" class="password-form">
              <div class="form-section">
                <h3 class="section-title">
                  <i class="pi pi-lock"></i>
                  Establecer tu Contraseña
                </h3>
                
                <div class="form-fields">
                  <div class="form-group">
                    <label for="password" class="form-label">Nueva Contraseña</label>
                    <div class="password-input-wrapper">
                      <i class="pi pi-lock input-icon"></i>
                      <input 
                        type="password" 
                        v-model="password" 
                        id="password"
                        class="form-input" 
                        placeholder="Ingresa tu nueva contraseña"
                        required 
                      />
                    </div>
                    <div v-if="errors.password" class="error-message">
                      <i class="pi pi-exclamation-triangle"></i>
                      <span>{{ errors.password[0] }}</span>
                    </div>
                  </div>
                  
                  <div class="form-group">
                    <label for="password_confirmation" class="form-label">Confirmar Contraseña</label>
                    <div class="password-input-wrapper">
                      <i class="pi pi-shield input-icon"></i>
                      <input 
                        type="password" 
                        v-model="password_confirmation" 
                        id="password_confirmation"
                        class="form-input" 
                        placeholder="Confirma tu contraseña"
                        required 
                      />
                    </div>
                    <div v-if="errors.password_confirmation" class="error-message">
                      <i class="pi pi-exclamation-triangle"></i>
                      <span>{{ errors.password_confirmation[0] }}</span>
                    </div>
                  </div>
                </div>
                
                <div class="password-requirements">
                  <h4 class="requirements-title">
                    <i class="pi pi-info-circle"></i>
                    Requisitos de la contraseña
                  </h4>
                  <div class="requirements-list">
                    <div class="requirement-item" :class="{ 'valid': passwordValidations.length }">
                      <i class="pi pi-check-circle"></i>
                      <span>Mínimo 8 caracteres</span>
                    </div>
                    <div class="requirement-item" :class="{ 'valid': passwordValidations.uppercase }">
                      <i class="pi pi-check-circle"></i>
                      <span>Al menos una letra mayúscula</span>
                    </div>
                    <div class="requirement-item" :class="{ 'valid': passwordValidations.lowercase }">
                      <i class="pi pi-check-circle"></i>
                      <span>Al menos una letra minúscula</span>
                    </div>
                    <div class="requirement-item" :class="{ 'valid': passwordValidations.number }">
                      <i class="pi pi-check-circle"></i>
                      <span>Al menos un número</span>
                    </div>
                  </div>
                </div>
                
                <button type="submit" class="submit-btn" :disabled="isSubmitting">
                  <i class="pi pi-check" v-if="!isSubmitting"></i>
                  <i class="pi pi-spinner pi-spin" v-else></i>
                  <span>{{ isSubmitting ? 'Estableciendo...' : 'Establecer Contraseña' }}</span>
                </button>
              </div>
            </form>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import axios from 'axios'
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import { validatePassword, passwordRequirementsMessage } from '@/js/validations/password'
import logo from '@/assets/logo.png'

const route = useRoute()
const router = useRouter()
const toast = useToast()

const token = route.query.token
const email = route.query.email
const username = route.query.name || ''

const password = ref('')
const password_confirmation = ref('')
const errors = ref({})
const isSubmitting = ref(false)

const passwordValidations = computed(() => {
  const pwd = password.value
  return {
    length: pwd.length >= 8,
    uppercase: /[A-Z]/.test(pwd),
    lowercase: /[a-z]/.test(pwd),
    number: /\d/.test(pwd)
  }
})

const setPassword = async () => {
  errors.value = {}
  isSubmitting.value = true
  
  if (!validatePassword(password.value)) {
    errors.value.password = [passwordRequirementsMessage]
  }
  if (password.value !== password_confirmation.value) {
    errors.value.password_confirmation = ['Las contraseñas no coinciden']
  }
  
  if (Object.keys(errors.value).length > 0) {
    isSubmitting.value = false
    return
  }
  
  try {
    await axios.post('/api/reset-password', {
      email: email,
      token: token,
      password: password.value,
      password_confirmation: password_confirmation.value,
    })
    
    errors.value = {}
    
    toast.add({
      severity: 'success',
      summary: '¡Éxito!',
      detail: 'Contraseña establecida correctamente. Redirigiendo al login...',
      life: 3000
    })
    
    setTimeout(() => {
      router.push('/login?verified=1')
    }, 1500)
    
  } catch (error) {
    errors.value = error.response?.data?.errors || {}
    const message = errors.value.password?.[0] ||
                   error.response?.data?.message ||
                   'No se pudo establecer la contraseña. Por favor, intenta de nuevo.'
    
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: message,
      life: 5000
    })
  } finally {
    isSubmitting.value = false
  }
}
</script>

<style scoped>
/* Main Container */
.email-confirmation-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.confirmation-background {
  min-height: 100vh;
  width: 100%;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
  position: relative;
  overflow: hidden;
}

.confirmation-background::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="confirm-pattern" width="25" height="25" patternUnits="userSpaceOnUse"><circle cx="12.5" cy="12.5" r="1.5" fill="rgba(255,255,255,0.1)"/><circle cx="6" cy="6" r="0.8" fill="rgba(255,255,255,0.05)"/><circle cx="19" cy="8" r="1" fill="rgba(255,255,255,0.08)"/></pattern></defs><rect width="100" height="100" fill="url(%23confirm-pattern)"/></svg>');
  opacity: 0.3;
}

.confirmation-content {
  max-width: 700px;
  width: 100%;
  position: relative;
  z-index: 1;
}

/* Confirmation Card */
.confirmation-card {
  background: white;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
  animation: fadeInUp 0.8s ease-out;
}

.confirmation-header {
  background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
  color: white;
  text-align: center;
  padding: 2rem 2rem 1.5rem;
  position: relative;
  overflow: hidden;
}

.confirmation-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="success-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><path d="M 5 5 L 15 15 M 15 5 L 5 15" stroke="rgba(255,255,255,0.1)" stroke-width="1"/></pattern></defs><rect width="100" height="100" fill="url(%23success-pattern)"/></svg>');
  opacity: 0.3;
}

.welcome-icon {
  font-size: 3rem;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
  animation: successPulse 2s infinite;
}

.logo-container {
  margin-bottom: 1.5rem;
  position: relative;
  z-index: 1;
}

.logo {
  height: 60px;
  width: auto;
}

.welcome-title {
  font-size: 2rem;
  font-weight: 700;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
}

.welcome-subtitle {
  font-size: 1.1rem;
  opacity: 0.9;
  margin: 0;
  line-height: 1.6;
  position: relative;
  z-index: 1;
}

/* Confirmation Body */
.confirmation-body {
  padding: 2rem 2rem;
}

/* Progress Section */
.progress-section {
  margin-bottom: 3rem;
}

.progress-steps {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 1rem;
}

.step {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.5rem;
  opacity: 0.5;
  transition: all 0.3s ease;
}

.step.completed,
.step.active {
  opacity: 1;
}

.step-circle {
  width: 50px;
  height: 50px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.2rem;
  color: white;
  background: #e9ecef;
  transition: all 0.3s ease;
}

.step.completed .step-circle {
  background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
  animation: completePulse 1s ease-out;
}

.step.active .step-circle {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  animation: activePulse 2s infinite;
}

.step-line {
  height: 2px;
  width: 60px;
  background: #e9ecef;
  position: relative;
}

.step.completed + .step-line {
  background: linear-gradient(90deg, #28a745 0%, #e9ecef 100%);
}

.step-label {
  font-size: 0.8rem;
  font-weight: 600;
  color: #6c757d;
  text-align: center;
}

.step.completed .step-label,
.step.active .step-label {
  color: #2c3e50;
}

/* Password Form */
.password-form {
  background: #f8f9fa;
  border-radius: 20px;
  padding: 2rem;
  border: 1px solid rgba(50, 145, 161, 0.1);
}

.form-section {
  margin-bottom: 2rem;
}

.section-title {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  color: #2c3e50;
  font-size: 1.25rem;
  font-weight: 600;
  margin-bottom: 2rem;
  padding-bottom: 1rem;
  border-bottom: 2px solid #e9ecef;
}

.section-title i {
  color: #3291a1;
  font-size: 1.1rem;
}

.form-fields {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  margin-bottom: 2rem;
}

.form-group {
  display: flex;
  flex-direction: column;
}

.form-label {
  font-weight: 600;
  color: #374151;
  margin-bottom: 0.5rem;
  font-size: 0.9rem;
}

.password-input-wrapper {
  position: relative;
}

.input-icon {
  position: absolute;
  left: 1rem;
  top: 50%;
  transform: translateY(-50%);
  color: #6b7280;
  z-index: 1;
}

.form-input {
  width: 100%;
  padding: 0.875rem 1rem 0.875rem 3rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  transition: all 0.3s ease;
  background: white;
}

.form-input:focus {
  outline: none;
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1);
}

.form-input::placeholder {
  color: #9ca3af;
}

.error-message {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  color: #dc2626;
  font-size: 0.875rem;
  font-weight: 500;
  margin-top: 0.5rem;
  padding: 0.5rem 0.75rem;
  background: #fef2f2;
  border: 1px solid #fecaca;
  border-radius: 8px;
}

.error-message i {
  font-size: 0.75rem;
}

/* Password Requirements */
.password-requirements {
  background: white;
  border-radius: 12px;
  padding: 1.5rem;
  margin-bottom: 2rem;
  border: 1px solid #e9ecef;
}

.requirements-title {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  color: #495057;
  font-size: 1rem;
  font-weight: 600;
  margin-bottom: 1rem;
}

.requirements-title i {
  color: #3291a1;
  font-size: 0.9rem;
}

.requirements-list {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 0.75rem;
}

.requirement-item {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  color: #6c757d;
  font-size: 0.875rem;
  transition: color 0.3s ease;
}

.requirement-item.valid {
  color: #28a745;
}

.requirement-item i {
  font-size: 0.75rem;
  opacity: 0.5;
  transition: opacity 0.3s ease;
}

.requirement-item.valid i {
  opacity: 1;
}

/* Submit Button */
.submit-btn {
  width: 100%;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  border-radius: 12px;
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

.submit-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 12px 35px rgba(50, 145, 161, 0.4);
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
}

.submit-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
  transform: none;
}

/* Animations */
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

@keyframes successPulse {
  0%, 100% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.05);
  }
}

@keyframes completePulse {
  0% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.1);
  }
  100% {
    transform: scale(1);
  }
}

@keyframes activePulse {
  0%, 100% {
    transform: scale(1);
    box-shadow: 0 0 0 0 rgba(50, 145, 161, 0.4);
  }
  50% {
    transform: scale(1.05);
    box-shadow: 0 0 0 10px rgba(50, 145, 161, 0);
  }
}

/* Mobile Responsive */
@media (max-width: 768px) {
  .confirmation-background {
    padding: 1rem;
  }
  
  .confirmation-header {
    padding: 2rem 1.5rem 1.5rem;
  }
  
  .welcome-title {
    font-size: 1.5rem;
  }
  
  .confirmation-body {
    padding: 2rem 1.5rem;
  }
  
  .password-form {
    padding: 1.5rem;
  }
  
  .progress-steps {
    flex-direction: column;
    gap: 1.5rem;
  }
  
  .step-line {
    width: 2px;
    height: 40px;
    transform: rotate(90deg);
  }
  
  .step-circle {
    width: 45px;
    height: 45px;
    font-size: 1.1rem;
  }
  
  .requirements-list {
    grid-template-columns: 1fr;
    gap: 0.5rem;
  }
}

@media (max-width: 480px) {
  .step-circle {
    width: 40px;
    height: 40px;
    font-size: 1rem;
  }
  
  .step-label {
    font-size: 0.75rem;
  }
  
  .section-title {
    font-size: 1.1rem;
  }
}
</style>