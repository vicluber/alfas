<template>
  <div class="verify-email-container">
    <div class="email-background">
      <div class="email-content">
        <div class="email-card">
          <div class="email-header">
            <div class="email-icon">
              <i class="pi pi-envelope"></i>
            </div>
            <div class="logo-container">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            <h1 class="email-title">Revisa tu Correo Electrónico</h1>
            <p class="email-subtitle">
              Te hemos enviado un enlace de verificación para activar tu cuenta
            </p>
          </div>
          
          <div class="email-body">
            <div class="email-illustration">
              <div class="mail-elements">
                <div class="mail-envelope">
                  <i class="pi pi-envelope"></i>
                </div>
                <div class="mail-check">
                  <i class="pi pi-check-circle"></i>
                </div>
                <div class="mail-send">
                  <i class="pi pi-send"></i>
                </div>
              </div>
            </div>
            
            <div class="instructions-section">
              <h3 class="instructions-title">¿Qué hacer ahora?</h3>
              <div class="instructions-grid">
                <div class="instruction-item">
                  <div class="instruction-number">1</div>
                  <div class="instruction-content">
                    <h4>Revisa tu bandeja de entrada</h4>
                    <p>Busca el email de verificación en tu correo</p>
                  </div>
                </div>
                <div class="instruction-item">
                  <div class="instruction-number">2</div>
                  <div class="instruction-content">
                    <h4>Haz clic en el enlace</h4>
                    <p>Abre el enlace para verificar tu cuenta</p>
                  </div>
                </div>
                <div class="instruction-item">
                  <div class="instruction-number">3</div>
                  <div class="instruction-content">
                    <h4>Inicia sesión</h4>
                    <p>Una vez verificado, ya puedes acceder</p>
                  </div>
                </div>
              </div>
            </div>
            
            <div class="help-section">
              <div class="help-card">
                <i class="pi pi-info-circle"></i>
                <div class="help-content">
                  <h4>¿No recibes el email?</h4>
                  <p>Revisa tu carpeta de spam o correo no deseado. Si aún no lo encuentras, puedes solicitar un nuevo email de verificación.</p>
                </div>
              </div>
            </div>
            
            <div class="email-actions">
              <button @click="resendEmail" class="resend-btn" :disabled="resending">
                <i class="pi pi-refresh" :class="{ 'pi-spin': resending }"></i>
                <span>{{ resending ? 'Enviando...' : 'Reenviar Email' }}</span>
              </button>
              <router-link to="/login" class="login-btn">
                <i class="pi pi-sign-in"></i>
                <span>Ir a Iniciar Sesión</span>
              </router-link>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useToast } from 'primevue/usetoast'
import logo from '@/assets/logo.png'

const toast = useToast()
const resending = ref(false)

const resendEmail = async () => {
  resending.value = true
  
  // Simulate API call
  setTimeout(() => {
    resending.value = false
    toast.add({
      severity: 'success',
      summary: 'Email Reenviado',
      detail: 'Se ha enviado un nuevo email de verificación',
      life: 3000
    })
  }, 2000)
}
</script>

<style scoped>
/* Main Container */
.verify-email-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.email-background {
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

.email-background::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="email-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1" fill="rgba(255,255,255,0.1)"/><circle cx="5" cy="15" r="0.5" fill="rgba(255,255,255,0.05)"/></pattern></defs><rect width="100" height="100" fill="url(%23email-pattern)"/></svg>');
  opacity: 0.3;
}

.email-content {
  max-width: 600px;
  width: 100%;
  position: relative;
  z-index: 1;
}

/* Email Card */
.email-card {
  background: white;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
  animation: fadeInUp 0.8s ease-out;
}

.email-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  text-align: center;
  padding: 3rem 2rem 2rem;
  position: relative;
  overflow: hidden;
}

.email-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="header-pattern" width="15" height="15" patternUnits="userSpaceOnUse"><path d="M 0 15 L 15 0 M -3.75 3.75 L 3.75 -3.75 M 11.25 18.75 L 18.75 11.25" stroke="rgba(255,255,255,0.1)" stroke-width="1"/></pattern></defs><rect width="100" height="100" fill="url(%23header-pattern)"/></svg>');
  opacity: 0.3;
}

.email-icon {
  font-size: 3rem;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
  animation: mailBounce 2s infinite;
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

.email-title {
  font-size: 2rem;
  font-weight: 700;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
}

.email-subtitle {
  font-size: 1.1rem;
  opacity: 0.9;
  margin: 0;
  line-height: 1.6;
  position: relative;
  z-index: 1;
}

/* Email Body */
.email-body {
  padding: 3rem 2rem;
}

/* Email Illustration */
.email-illustration {
  position: relative;
  height: 120px;
  margin-bottom: 3rem;
}

.mail-elements {
  position: relative;
  height: 100%;
}

.mail-envelope {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 2rem;
  color: white;
  animation: pulse 2s infinite;
  box-shadow: 0 10px 30px rgba(50, 145, 161, 0.3);
}

.mail-check {
  position: absolute;
  top: 10px;
  right: 20%;
  width: 50px;
  height: 50px;
  background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.2rem;
  color: white;
  animation: checkPulse 2s infinite 0.5s;
}

.mail-send {
  position: absolute;
  bottom: 10px;
  left: 20%;
  width: 45px;
  height: 45px;
  background: linear-gradient(135deg, #17a2b8 0%, #138496 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1rem;
  color: white;
  animation: sendFloat 3s ease-in-out infinite;
}

/* Instructions Section */
.instructions-section {
  margin-bottom: 3rem;
}

.instructions-title {
  text-align: center;
  color: #2c3e50;
  font-size: 1.5rem;
  font-weight: 600;
  margin-bottom: 2rem;
}

.instructions-grid {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.instruction-item {
  display: flex;
  align-items: flex-start;
  background: #f8f9fa;
  border-radius: 16px;
  padding: 1.5rem;
  border-left: 4px solid #3291a1;
  transition: all 0.3s ease;
}

.instruction-item:hover {
  background: #e9ecef;
  transform: translateX(5px);
}

.instruction-number {
  width: 40px;
  height: 40px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  font-size: 1.1rem;
  margin-right: 1rem;
  flex-shrink: 0;
}

.instruction-content h4 {
  color: #2c3e50;
  font-size: 1.1rem;
  font-weight: 600;
  margin-bottom: 0.5rem;
}

.instruction-content p {
  color: #6c757d;
  margin: 0;
  font-size: 0.9rem;
  line-height: 1.4;
}

/* Help Section */
.help-section {
  margin-bottom: 3rem;
}

.help-card {
  background: linear-gradient(135deg, #e7f3ff 0%, #cce7ff 100%);
  border: 1px solid #b3d9ff;
  border-radius: 16px;
  padding: 1.5rem;
  display: flex;
  align-items: flex-start;
  gap: 1rem;
}

.help-card i {
  color: #0066cc;
  font-size: 1.5rem;
  margin-top: 0.25rem;
  flex-shrink: 0;
}

.help-content h4 {
  color: #004080;
  font-size: 1.1rem;
  font-weight: 600;
  margin-bottom: 0.5rem;
}

.help-content p {
  color: #004080;
  margin: 0;
  font-size: 0.9rem;
  line-height: 1.5;
}

/* Email Actions */
.email-actions {
  display: flex;
  gap: 1rem;
  justify-content: center;
  flex-wrap: wrap;
}

.resend-btn, .login-btn {
  padding: 1rem 2rem;
  border-radius: 12px;
  font-size: 1rem;
  font-weight: 600;
  text-decoration: none;
  transition: all 0.3s ease;
  display: inline-flex;
  align-items: center;
  gap: 0.75rem;
  border: none;
  cursor: pointer;
}

.resend-btn {
  background: linear-gradient(135deg, #6c757d 0%, #5a6268 100%);
  color: white;
  box-shadow: 0 6px 20px rgba(108, 117, 125, 0.3);
}

.resend-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba(108, 117, 125, 0.4);
  background: linear-gradient(135deg, #5a6268 0%, #495057 100%);
}

.resend-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
  transform: none;
}

.login-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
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

@keyframes mailBounce {
  0%, 20%, 50%, 80%, 100% {
    transform: translateY(0);
  }
  40% {
    transform: translateY(-10px);
  }
  60% {
    transform: translateY(-5px);
  }
}

@keyframes pulse {
  0%, 100% {
    transform: translate(-50%, -50%) scale(1);
  }
  50% {
    transform: translate(-50%, -50%) scale(1.05);
  }
}

@keyframes checkPulse {
  0%, 100% {
    transform: scale(1);
    opacity: 1;
  }
  50% {
    transform: scale(1.1);
    opacity: 0.8;
  }
}

@keyframes sendFloat {
  0%, 100% {
    transform: translateY(0px);
  }
  50% {
    transform: translateY(-10px);
  }
}

/* Mobile Responsive */
@media (max-width: 768px) {
  .email-background {
    padding: 1rem;
  }
  
  .email-header {
    padding: 2rem 1.5rem 1.5rem;
  }
  
  .email-title {
    font-size: 1.5rem;
  }
  
  .email-body {
    padding: 2rem 1.5rem;
  }
  
  .email-actions {
    flex-direction: column;
  }
  
  .instruction-item {
    padding: 1rem;
  }
  
  .instruction-number {
    width: 35px;
    height: 35px;
    font-size: 1rem;
  }
  
  .email-illustration {
    height: 100px;
    margin-bottom: 2rem;
  }
  
  .mail-envelope {
    width: 60px;
    height: 60px;
    font-size: 1.5rem;
  }
  
  .mail-check {
    width: 40px;
    height: 40px;
    font-size: 1rem;
  }
  
  .mail-send {
    width: 35px;
    height: 35px;
    font-size: 0.9rem;
  }
}
</style>
