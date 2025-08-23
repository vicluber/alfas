<template>
  <div class="reset-password-container">
    <div class="reset-background">
      <div class="reset-content">
        <!-- Success State -->
        <div v-if="successMessage" class="success-card">
          <div class="success-header">
            <div class="success-icon">
              <i class="pi pi-check-circle"></i>
            </div>
            <div class="logo-container">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            <h1 class="success-title">¡Contraseña Restablecida!</h1>
            <p class="success-subtitle">{{ successMessage }}</p>
          </div>
          
          <div class="success-body">
            <div class="success-illustration">
              <div class="shield-animation">
                <div class="shield">
                  <i class="pi pi-shield"></i>
                </div>
                <div class="check-mark">
                  <i class="pi pi-check"></i>
                </div>
              </div>
            </div>
            
            <div class="success-message">
              <h3 class="message-title">Tu cuenta está protegida</h3>
              <p class="message-text">Ya puedes iniciar sesión con tu nueva contraseña de forma segura.</p>
            </div>
            
            <div class="success-actions">
              <router-link to="/login" class="login-btn">
                <i class="pi pi-sign-in"></i>
                <span>Iniciar Sesión</span>
              </router-link>
            </div>
          </div>
        </div>

        <!-- Form State -->
        <div v-else class="reset-card">
          <div class="reset-header">
            <div class="reset-icon">
              <i class="pi pi-shield"></i>
            </div>
            <div class="logo-container">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            <h1 class="reset-title">Restablecer Contraseña</h1>
            <p class="reset-subtitle">
              Crea una nueva contraseña segura para tu cuenta
            </p>
          </div>
          
          <div class="reset-body">
            <form @submit.prevent="resetPassword" class="reset-form">
              <div class="form-section">
                <h3 class="section-title">
                  <i class="pi pi-lock"></i>
                  Nueva Contraseña
                </h3>
                
                <div class="form-fields">
                  <div class="form-group">
                    <label for="password" class="form-label">Contraseña</label>
                    <div class="input-wrapper">
                      <i class="pi pi-lock input-icon"></i>
                      <InputText 
                        v-model="password" 
                        type="password" 
                        id="password"
                        class="form-input"
                        placeholder="Ingresa tu nueva contraseña"
                        required 
                      />
                    </div>
                  </div>
                  
                  <div class="form-group">
                    <label for="passwordConfirmation" class="form-label">Confirmar Contraseña</label>
                    <div class="input-wrapper">
                      <i class="pi pi-shield input-icon"></i>
                      <InputText 
                        v-model="passwordConfirmation" 
                        type="password" 
                        id="passwordConfirmation"
                        class="form-input"
                        placeholder="Confirma tu nueva contraseña"
                        required 
                      />
                    </div>
                  </div>
                </div>
                
                <!-- Password Requirements -->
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
                
                <!-- Error Message -->
                <div v-if="error" class="error-message">
                  <i class="pi pi-exclamation-triangle"></i>
                  <span>{{ error }}</span>
                </div>
                
                <button type="submit" class="submit-btn" :disabled="loading || !isFormValid">
                  <i class="pi pi-spinner pi-spin" v-if="loading"></i>
                  <i class="pi pi-shield" v-else></i>
                  <span>{{ loading ? 'Restableciendo...' : 'Restablecer Contraseña' }}</span>
                </button>
              </div>
            </form>
            
            <div class="form-footer">
              <div class="divider">
                <span>o</span>
              </div>
              <router-link to="/login" class="back-link">
                <i class="pi pi-arrow-left"></i>
                <span>Volver al Inicio de Sesión</span>
              </router-link>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import InputText from 'primevue/inputtext'
import api from '@/js/services/api'
import logo from '@/assets/logo.png'
import { validatePassword, passwordRequirementsMessage } from '@/js/validations/password'

const password = ref('')
const passwordConfirmation = ref('')
const error = ref('')
const successMessage = ref('')
const loading = ref(false)

const router = useRouter()
const route = useRoute()

const token = ref('')
const email = ref('')

// Password validation computed properties
const passwordValidations = computed(() => {
  const pwd = password.value
  return {
    length: pwd.length >= 8,
    uppercase: /[A-Z]/.test(pwd),
    lowercase: /[a-z]/.test(pwd),
    number: /\d/.test(pwd)
  }
})

const isFormValid = computed(() => {
  return passwordValidations.value.length &&
         passwordValidations.value.uppercase &&
         passwordValidations.value.lowercase &&
         passwordValidations.value.number &&
         password.value === passwordConfirmation.value &&
         password.value.length > 0
})

onMounted(() => {
  token.value = route.query.token || ''
  email.value = route.query.email || ''

  if (!token.value || !email.value) {
    error.value = 'Enlace de restablecimiento inválido o expirado'
  }
})

const resetPassword = async () => {
  error.value = '';

  if (!validatePassword(password.value)) {
    error.value = passwordRequirementsMessage;
    return;
  }

  if (password.value !== passwordConfirmation.value) {
    error.value = 'Las contraseñas no coinciden';
    return;
  }

  loading.value = true;

  try {
    const response = await api.resetPassword({
      email: email.value,
      token: token.value,
      password: password.value,
      password_confirmation: passwordConfirmation.value
    });
    successMessage.value = response.data.message;
  } catch (err) {
    error.value = err.response?.data?.message || 'Error al restablecer la contraseña';
  } finally {
    loading.value = false;
  }
};
</script>

<style scoped>
/* Main Container */
.reset-password-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.reset-background {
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

.reset-background::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="reset-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1.5" fill="rgba(255,255,255,0.1)"/><rect x="5" y="5" width="10" height="10" fill="none" stroke="rgba(255,255,255,0.05)" stroke-width="0.5"/></pattern></defs><rect width="100" height="100" fill="url(%23reset-pattern)"/></svg>');
  opacity: 0.3;
}

.reset-content {
  max-width: 600px;
  width: 100%;
  position: relative;
  z-index: 1;
}

/* Common Card Styles */
.reset-card, .success-card {
  background: white;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
  animation: fadeInUp 0.8s ease-out;
}

/* Reset Password Card */
.reset-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  text-align: center;
  padding: 2rem 2rem 1.5rem;
  position: relative;
  overflow: hidden;
}

.reset-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="shield-pattern" width="15" height="15" patternUnits="userSpaceOnUse"><polygon points="7.5,1 12,5 7.5,9 3,5" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23shield-pattern)"/></svg>');
  opacity: 0.3;
}

.reset-icon {
  font-size: 3rem;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
  animation: shieldPulse 2s infinite;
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

.reset-title {
  font-size: 2rem;
  font-weight: 700;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
}

.reset-subtitle {
  font-size: 1.1rem;
  opacity: 0.9;
  margin: 0;
  line-height: 1.6;
  position: relative;
  z-index: 1;
}

.reset-body {
  padding: 2rem 2rem;
}

.reset-form {
  margin-bottom: 2rem;
}

.form-section {
  background: #f8f9fa;
  border-radius: 16px;
  padding: 2rem;
  border: 1px solid rgba(50, 145, 161, 0.1);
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

.input-wrapper {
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

.error-message {
  background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
  color: white;
  padding: 1rem 1.5rem;
  border-radius: 12px;
  margin-bottom: 1.5rem;
  display: flex;
  align-items: center;
  gap: 0.75rem;
  font-weight: 500;
  animation: shake 0.5s ease-in-out;
}

.error-message i {
  font-size: 1.2rem;
}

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
  opacity: 0.6;
  cursor: not-allowed;
  transform: none;
  background: #6c757d;
}

.form-footer {
  text-align: center;
}

.divider {
  margin: 1.5rem 0;
  position: relative;
}

.divider::before {
  content: '';
  position: absolute;
  top: 50%;
  left: 0;
  right: 0;
  height: 1px;
  background: #e5e7eb;
}

.divider span {
  background: white;
  color: #6b7280;
  padding: 0 1rem;
  position: relative;
  z-index: 1;
}

.back-link {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  color: #3291a1;
  text-decoration: none;
  font-weight: 500;
  transition: all 0.3s ease;
  padding: 0.5rem 1rem;
  border-radius: 8px;
}

.back-link:hover {
  color: #2c7d8c;
  background: rgba(50, 145, 161, 0.1);
  transform: translateY(-1px);
  text-decoration: none;
}

/* Success Card */
.success-header {
  background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
  color: white;
  text-align: center;
  padding: 3rem 2rem 2rem;
  position: relative;
  overflow: hidden;
}

.success-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="success-pattern" width="15" height="15" patternUnits="userSpaceOnUse"><circle cx="7.5" cy="7.5" r="1" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23success-pattern)"/></svg>');
  opacity: 0.3;
}

.success-icon {
  font-size: 3rem;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
  animation: successPulse 2s infinite;
}

.success-title {
  font-size: 2rem;
  font-weight: 700;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
}

.success-subtitle {
  font-size: 1.1rem;
  opacity: 0.9;
  margin: 0;
  line-height: 1.6;
  position: relative;
  z-index: 1;
}

.success-body {
  padding: 2rem 2rem;
}

.success-illustration {
  text-align: center;
  margin-bottom: 3rem;
}

.shield-animation {
  position: relative;
  display: inline-block;
}

.shield {
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 2rem;
  color: white;
  animation: shieldFloat 3s ease-in-out infinite;
  box-shadow: 0 10px 30px rgba(50, 145, 161, 0.3);
}

.check-mark {
  position: absolute;
  top: -10px;
  right: -10px;
  width: 40px;
  height: 40px;
  background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1rem;
  color: white;
  animation: checkBounce 1s ease-out 0.5s both;
}

.success-message {
  text-align: center;
  margin-bottom: 3rem;
}

.message-title {
  color: #2c3e50;
  font-size: 1.5rem;
  font-weight: 600;
  margin-bottom: 1rem;
}

.message-text {
  color: #6c757d;
  font-size: 1rem;
  line-height: 1.6;
  margin: 0;
}

.success-actions {
  text-align: center;
}

.login-btn {
  display: inline-flex;
  align-items: center;
  gap: 0.75rem;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  text-decoration: none;
  padding: 1rem 2rem;
  border-radius: 12px;
  font-weight: 600;
  transition: all 0.3s ease;
  box-shadow: 0 6px 20px rgba(50, 145, 161, 0.3);
}

.login-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba(50, 145, 161, 0.4);
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
  color: white;
  text-decoration: none;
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

@keyframes shieldPulse {
  0%, 100% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.05);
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

@keyframes shieldFloat {
  0%, 100% {
    transform: translateY(0px);
  }
  50% {
    transform: translateY(-10px);
  }
}

@keyframes checkBounce {
  0% {
    transform: scale(0);
    opacity: 0;
  }
  50% {
    transform: scale(1.2);
  }
  100% {
    transform: scale(1);
    opacity: 1;
  }
}

@keyframes shake {
  0%, 100% { transform: translateX(0); }
  25% { transform: translateX(-5px); }
  75% { transform: translateX(5px); }
}

/* Mobile Responsive */
@media (max-width: 768px) {
  .reset-background {
    padding: 1rem;
  }
  
  .reset-header, .success-header {
    padding: 2rem 1.5rem 1.5rem;
  }
  
  .reset-title, .success-title {
    font-size: 1.5rem;
  }
  
  .reset-body, .success-body {
    padding: 2rem 1.5rem;
  }
  
  .form-section {
    padding: 1.5rem;
  }
  
  .requirements-list {
    grid-template-columns: 1fr;
    gap: 0.5rem;
  }
}

@media (max-width: 480px) {
  .section-title {
    font-size: 1.1rem;
  }
  
  .shield {
    width: 60px;
    height: 60px;
    font-size: 1.5rem;
  }
  
  .check-mark {
    width: 35px;
    height: 35px;
    font-size: 0.9rem;
  }
}
</style>
