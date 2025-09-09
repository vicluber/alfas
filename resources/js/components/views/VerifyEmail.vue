<template>
  <div>
    <div class="dashboard-container">
      <div class="dashboard-content">
        
        <!-- Header Section -->
        <div class="dashboard-header">
          <div class="dashboard-header-content">
            <div class="dashboard-header-icon">
              <i class="pi pi-envelope"></i>
            </div>
            <div class="logo-container">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            <h1 class="dashboard-title">Revisa tu Email</h1>
            <p class="dashboard-subtitle">
              Te hemos enviado un enlace de verificación para activar tu cuenta
            </p>
          </div>
        </div>

        <!-- Main Content -->
        <div class="dashboard-body">
          
          <!-- Instructions Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-list-check"></i>
              <h3>¿Qué hacer ahora?</h3>
            </div>
            <div class="modern-card-body">
              <div class="content-grid">
                <div class="grid-item instruction-item">
                  <div class="instruction-number">1</div>
                  <div class="instruction-content">
                    <h4>Revisa tu bandeja de entrada</h4>
                    <p>Busca el email de verificación en tu correo</p>
                  </div>
                </div>
                <div class="grid-item instruction-item">
                  <div class="instruction-number">2</div>
                  <div class="instruction-content">
                    <h4>Haz clic en el enlace</h4>
                    <p>Abre el enlace para verificar tu cuenta</p>
                  </div>
                </div>
                <div class="grid-item instruction-item">
                  <div class="instruction-number">3</div>
                  <div class="instruction-content">
                    <h4>Inicia sesión</h4>
                    <p>Una vez verificado, ya puedes acceder</p>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Login Navigation Section -->
          <div class="modern-card">
            <div class="modern-card-body text-center">
              <p class="form-subtitle mb-3">¿Ya verificaste tu email?</p>
              <router-link to="/login" class="btn-primary">
                <i class="pi pi-sign-in"></i>
                <span>Ir a Iniciar Sesión</span>
              </router-link>
            </div>
          </div>

          <!-- Help Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-info-circle"></i>
              <h3>¿No recibiste el email?</h3>
            </div>
            <div class="modern-card-body">
              <p class="form-subtitle mb-4">
                Revisa tu carpeta de spam o correo no deseado. Si aún no lo encuentras, puedes solicitar un nuevo email de verificación.
              </p>
              
              <div class="form-section">
                <FloatLabel variant="in">
                  <InputText
                    v-model="emailAddress"
                    inputId="resend-email"
                    type="email"
                    class="w-100"
                    :disabled="resending"
                  />
                  <label for="resend-email">Tu dirección de email</label>
                </FloatLabel>
                
                <div class="form-actions mt-3">
                  <button @click="resendEmail" class="action-btn" :disabled="resending || !emailAddress">
                    <i class="pi pi-refresh" :class="{ 'pi-spin': resending }"></i>
                    <span>{{ resending ? 'Enviando...' : 'Reenviar Email de Verificación' }}</span>
                  </button>
                </div>
              </div>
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
import { InputText, FloatLabel } from 'primevue'
import logo from '@/assets/logo.png'
import api from '@/js/services/api'

const toast = useToast()
const resending = ref(false)
const emailAddress = ref('')

const resendEmail = async () => {
  if (!emailAddress.value) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Por favor ingresa tu dirección de email',
      life: 3000
    })
    return
  }

  resending.value = true
  
  try {
    await api.resendVerificationEmail(emailAddress.value)
    toast.add({
      severity: 'success',
      summary: 'Email Reenviado',
      detail: 'Se ha enviado un nuevo email de verificación a tu dirección de correo',
      life: 5000
    })
  } catch (error) {
    const message = error.response?.data?.message || 'Error al reenviar el email de verificación. Por favor, inténtalo de nuevo.'
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: message,
      life: 3000
    })
  } finally {
    resending.value = false
  }
}
</script>

<style lang="scss" scoped>
// Component-specific styles only - use centralized classes for everything else

.instruction-item {
  display: flex;
  align-items: flex-start;
  background: #f8f9fa;
  border-radius: 16px;
  padding: 1.5rem;
  border-left: 4px solid #3291a1;
  transition: all 0.3s ease;

  &:hover {
    background: #e9ecef;
    transform: translateX(5px);
  }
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

// Responsive
@media (max-width: 768px) {
  .instruction-item {
    padding: 1rem;
  }
  
  .instruction-number {
    width: 35px;
    height: 35px;
    font-size: 1rem;
  }
}
</style>
