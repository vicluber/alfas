<template>
  <div class="login-container" v-if="!userStore.isLoggedIn">
    <div class="login-background">
      <div class="login-content">
        <!-- Left Side - Hero -->
        <div class="login-hero">
          <div class="hero-content">
            <div class="form-header">
              <div class="logo-container">
                <img :src="logo" alt="Alfas Logo" class="logo" />
              </div>
            </div>
            <h1 class="hero-title">Bienvenido a Alfas</h1>
            <p class="hero-subtitle">
              Descubre el mundo con descuentos exclusivos y vive experiencias únicas
            </p>
          </div>
        </div>

        <!-- Right Side - Login Form -->
        <div class="login-form-section">
          <div class="form-container">
            <!-- Success Message -->
            <div v-if="emailVerified" class="success-message">
              <i class="pi pi-check-circle"></i>
              <span>¡Correo verificado exitosamente! Ahora puedes iniciar sesión.</span>
            </div>

            <!-- Login Form -->
            <form @submit.prevent="login" class="login-form">
              <div class="input-group">
                <label for="email" class="input-label">Correo electrónico</label>
                <div class="input-wrapper">
                  <i class="pi pi-envelope input-icon"></i>
                  <InputText 
                    v-model="email" 
                    type="email" 
                    id="email"
                    placeholder="nombre@ejemplo.com"
                    class="form-input"
                    required
                  />
                </div>
              </div>

              <div class="input-group">
                <label for="password" class="input-label">Contraseña</label>
                <div class="input-wrapper">
                  <i class="pi pi-lock input-icon"></i>
                  <InputText 
                    v-model="password" 
                    type="password" 
                    id="password"
                    placeholder="Tu contraseña"
                    class="form-input"
                    required
                  />
                </div>
              </div>

              <!-- Error Message -->
              <div v-if="error" class="error-message">
                <i class="pi pi-exclamation-triangle"></i>
                <span>{{ error }}</span>
              </div>

              <!-- Submit Button -->
              <button type="submit" class="login-btn" :disabled="loading">
                <i v-if="loading" class="pi pi-spinner pi-spin"></i>
                <span v-else>Iniciar Sesión</span>
              </button>
            </form>

            <!-- Additional Links -->
            <div class="form-footer">
              <router-link to="/forgot-password" class="forgot-link">
                <i class="pi pi-question-circle"></i>
                ¿Olvidaste tu contraseña?
              </router-link>
              
              <div class="divider">
                <span>o</span>
              </div>
              
              <router-link to="/" class="back-link">
                <i class="pi pi-arrow-left"></i>
                Volver al inicio
              </router-link>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>


<script setup>
import { ref, computed } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import InputText from 'primevue/inputtext';
import { validatePassword, passwordRequirementsMessage } from '@/js/validations/password';
import api from '@/js/services/api';
import { useUserStore } from '@/js/stores/user';
import { hydrateStores } from '@/js/helpers/hydrateStores';
import logo from '@/assets/logo.png';
const email = ref('');
const password = ref('');
const error = ref('');
const loading = ref(false);

const router = useRouter();
const route = useRoute();
const emailVerified = computed(() => route.query.verified === '1');
const userStore = useUserStore();

const login = async () => {
        error.value = '';
        loading.value = true;
        
        if (!validatePassword(password.value)) {
                error.value = passwordRequirementsMessage;
                loading.value = false;
                return;
        }
        try {
                const res = await api.login({ email: email.value, password: password.value });
                userStore.setUser(res.data.user);
                await hydrateStores();
                router.push('/');
        } catch (err) {
                error.value = err.response?.data?.message || 'Error al iniciar sesión';
        } finally {
                loading.value = false;
        }
};
const register = () => {
	error.value = '';
        if (password.value !== confirmPassword.value) {
                error.value = 'Las contraseñas no coinciden';
                return;
        }
};
</script>

<style lang="scss" scoped>
/* Main Container */
.login-container {
  min-height: 100vh;
  width: 100vw;
  display: flex;
  align-items: center;
  justify-content: center;
}

.login-background {
  min-height: 100vh;
  width: 100%;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
}

.login-content {
  max-width: 1200px;
  width: 100%;
  background: white;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
  display: grid;
  grid-template-columns: 1fr 1fr;
  min-height: 600px;
}

/* Left Side - Hero */
.login-hero {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 3rem;
  position: relative;
  overflow: hidden;
}

.login-hero::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="dots" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1.5" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23dots)"/></svg>');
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
  text-shadow: 0 4px 20px rgba(255, 107, 107, 0.3);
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
.login-form-section {
  padding: 3rem;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #fafafa;
}

.form-container {
  width: 100%;
  max-width: 400px;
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

/* Success Message */
.success-message {
  background: linear-gradient(135deg, #4ade80 0%, #22c55e 100%);
  color: white;
  padding: 1rem 1.5rem;
  border-radius: 12px;
  margin-bottom: 1.5rem;
  display: flex;
  align-items: center;
  gap: 0.75rem;
  font-weight: 500;
  animation: fadeInUp 0.6s ease-out;
}

.success-message i {
  font-size: 1.2rem;
}

/* Form Styling */
.login-form {
  margin-bottom: 2rem;
}

.input-group {
  margin-bottom: 1.5rem;
}

.input-label {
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

/* Error Message */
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

/* Login Button */
.login-btn {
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

.login-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 12px 35px rgba(50, 145, 161, 0.4);
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
}

.login-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
  transform: none;
}

/* Form Footer */
.form-footer {
  text-align: center;
}

.forgot-link, .back-link {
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

.forgot-link:hover, .back-link:hover {
  color: #2c7d8c;
  background: rgba(50, 145, 161, 0.1);
  transform: translateY(-1px);
}

.divider {
  margin: 1rem 0;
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
  background: #fafafa;
  color: #6b7280;
  padding: 0 1rem;
  position: relative;
  z-index: 1;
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

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes shake {
  0%, 100% { transform: translateX(0); }
  25% { transform: translateX(-5px); }
  75% { transform: translateX(5px); }
}

/* Mobile Layout */
@media (max-width: 768px) {
  .login-content {
    grid-template-columns: 1fr;
    margin: 1rem;
  }
  
  .login-hero {
    padding: 2rem;
    min-height: 300px;
  }
  
  .hero-title {
    font-size: 2rem;
  }
  
  .hero-subtitle {
    font-size: 1rem;
  }
  
  .login-form-section {
    padding: 2rem;
  }
  
  .form-title {
    font-size: 1.75rem;
  }
}
</style>
