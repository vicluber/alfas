<template>
  <div class="forgot-password-container">
    <div class="forgot-background">
      <div class="forgot-content">
        <!-- Success State -->
        <div v-if="successMessage" class="success-card">
          <div class="success-header">
            <div class="success-icon">
              <i class="pi pi-check-circle"></i>
            </div>
            <div class="logo-container">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            <h1 class="success-title">¡Enlace Enviado!</h1>
            <p class="success-subtitle">{{ successMessage }}</p>
          </div>
          
          <div class="success-body">
            <div class="success-illustration">
              <div class="mail-animation">
                <div class="envelope">
                  <i class="pi pi-envelope"></i>
                </div>
                <div class="check-mark">
                  <i class="pi pi-check"></i>
                </div>
              </div>
            </div>
            
            <div class="success-instructions">
              <h3 class="instructions-title">Próximos pasos:</h3>
              <div class="instruction-list">
                <div class="instruction-item">
                  <i class="pi pi-envelope"></i>
                  <span>Revisa tu bandeja de entrada</span>
                </div>
                <div class="instruction-item">
                  <i class="pi pi-link"></i>
                  <span>Haz clic en el enlace del email</span>
                </div>
                <div class="instruction-item">
                  <i class="pi pi-key"></i>
                  <span>Establece tu nueva contraseña</span>
                </div>
              </div>
            </div>
            
            <div class="success-actions">
              <router-link to="/login" class="back-btn">
                <i class="pi pi-arrow-left"></i>
                <span>Volver al Login</span>
              </router-link>
            </div>
          </div>
        </div>

        <!-- Form State -->
        <div v-else class="forgot-card">
          <div class="forgot-header">
            <div class="forgot-icon">
              <i class="pi pi-key"></i>
            </div>
            <div class="logo-container">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            <h1 class="forgot-title">Recuperar Contraseña</h1>
            <p class="forgot-subtitle">
              Ingresa tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña
            </p>
          </div>
          
          <div class="forgot-body">
            <form @submit.prevent="forgotPassword" class="forgot-form">
              <div class="form-group">
                <label for="email" class="form-label">Correo Electrónico</label>
                <div class="input-wrapper">
                  <i class="pi pi-envelope input-icon"></i>
                  <InputText 
                    v-model="email" 
                    type="email" 
                    id="email"
                    class="form-input"
                    placeholder="nombre@ejemplo.com"
                    required 
                  />
                </div>
              </div>
              
              <!-- Error Message -->
              <div v-if="error" class="error-message">
                <i class="pi pi-exclamation-triangle"></i>
                <span>{{ error }}</span>
              </div>
              
              <button type="submit" class="submit-btn" :disabled="loading">
                <i class="pi pi-spinner pi-spin" v-if="loading"></i>
                <i class="pi pi-send" v-else></i>
                <span>{{ loading ? 'Enviando...' : 'Enviar Enlace' }}</span>
              </button>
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
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import InputText from 'primevue/inputtext';
import api from '@/js/services/api';
import logo from '@/assets/logo.png';

const email = ref('');
const error = ref('');
const successMessage = ref('');
const loading = ref(false);

const router = useRouter();

const forgotPassword = async () => {
	error.value = '';
	loading.value = true;

	try {
		const response = await api.forgotPassword({ email: email.value });
		successMessage.value = response.data.message;
	} catch (err) {
		error.value = err.response?.data?.message || 'Error al enviar el enlace de recuperación';
	} finally {
		loading.value = false;
	}
};
</script>

<style scoped>
/* Main Container */
.forgot-password-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.forgot-background {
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

.forgot-background::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="forgot-pattern" width="25" height="25" patternUnits="userSpaceOnUse"><path d="M 12.5 0 L 12.5 25 M 0 12.5 L 25 12.5" stroke="rgba(255,255,255,0.1)" stroke-width="0.5"/></pattern></defs><rect width="100" height="100" fill="url(%23forgot-pattern)"/></svg>');
  opacity: 0.3;
}

.forgot-content {
  max-width: 500px;
  width: 100%;
  position: relative;
  z-index: 1;
}

/* Common Card Styles */
.forgot-card, .success-card {
  background: white;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
  animation: fadeInUp 0.8s ease-out;
}

/* Forgot Password Card */
.forgot-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  text-align: center;
  padding: 3rem 2rem 2rem;
  position: relative;
  overflow: hidden;
}

.forgot-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="key-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23key-pattern)"/></svg>');
  opacity: 0.3;
}

.forgot-icon {
  font-size: 3rem;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
  animation: keyShake 2s infinite;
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

.forgot-title {
  font-size: 2rem;
  font-weight: 700;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
}

.forgot-subtitle {
  font-size: 1.1rem;
  opacity: 0.9;
  margin: 0;
  line-height: 1.6;
  position: relative;
  z-index: 1;
}

.forgot-body {
  padding: 3rem 2rem;
}

.forgot-form {
  margin-bottom: 2rem;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-label {
  display: block;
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
  padding: 1rem 2rem;
  font-size: 1.1rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 8px 25px rgba(50, 145, 161, 0.3);
  margin-bottom: 1.5rem;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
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
  padding: 3rem 2rem;
}

.success-illustration {
  text-align: center;
  margin-bottom: 3rem;
}

.mail-animation {
  position: relative;
  display: inline-block;
}

.envelope {
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 2rem;
  color: white;
  animation: mailFloat 3s ease-in-out infinite;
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

.success-instructions {
  margin-bottom: 3rem;
}

.instructions-title {
  text-align: center;
  color: #2c3e50;
  font-size: 1.25rem;
  font-weight: 600;
  margin-bottom: 1.5rem;
}

.instruction-list {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.instruction-item {
  display: flex;
  align-items: center;
  gap: 1rem;
  background: #f8f9fa;
  padding: 1rem 1.5rem;
  border-radius: 12px;
  border-left: 4px solid #28a745;
  transition: all 0.3s ease;
}

.instruction-item:hover {
  background: #e9ecef;
  transform: translateX(5px);
}

.instruction-item i {
  color: #28a745;
  font-size: 1.2rem;
  flex-shrink: 0;
}

.instruction-item span {
  color: #495057;
  font-weight: 500;
}

.success-actions {
  text-align: center;
}

.back-btn {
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

.back-btn:hover {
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

@keyframes keyShake {
  0%, 50%, 100% {
    transform: rotate(0deg);
  }
  10%, 30% {
    transform: rotate(-2deg);
  }
  20%, 40% {
    transform: rotate(2deg);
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

@keyframes mailFloat {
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
  .forgot-background {
    padding: 1rem;
  }
  
  .forgot-header, .success-header {
    padding: 2rem 1.5rem 1.5rem;
  }
  
  .forgot-title, .success-title {
    font-size: 1.5rem;
  }
  
  .forgot-body, .success-body {
    padding: 2rem 1.5rem;
  }
  
  .instruction-list {
    gap: 0.75rem;
  }
  
  .instruction-item {
    padding: 0.875rem 1rem;
  }
}
</style>