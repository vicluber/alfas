<template>
  <div class="general-background">
    <div class="auth-container">
      <div class="auth-content">
        <!-- Hero Section -->
        <div class="auth-hero">
          <div class="auth-hero-content">
            <div class="logo-container logo-container--hero">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            <h1 class="hero-title">Establece tu <span class="title-highlight">Contraseña</span></h1>
            <p class="hero-subtitle">
              Crea una contraseña segura para acceder a tu cuenta
            </p>
            <div class="hero-features">
              <div class="feature-item">
                <i class="pi pi-shield"></i>
                <span>Seguridad avanzada</span>
              </div>
              <div class="feature-item">
                <i class="pi pi-lock"></i>
                <span>Acceso protegido</span>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle"></i>
                <span>Validación completa</span>
              </div>
            </div>
          </div>
        </div>

        <!-- Form Section -->
        <div class="auth-form-section">
          <div class="auth-form-container">
            <div class="form-header">
              <div class="logo-container">
                <img :src="logo" alt="Alfas Logo" class="logo--auth" />
              </div>
              <h2 class="form-title">Nueva Contraseña</h2>
              <p class="form-subtitle">Ingresa una contraseña segura para tu cuenta</p>
            </div>

            <form @submit.prevent="setPassword" class="form-fields">
              <div class="input-group">
                <label for="password" class="input-label d-none">Nueva Contraseña</label>
                <div class="input-wrapper">
                  <i class="pi pi-lock input-icon"></i>
                  <InputText 
                    v-model="password" 
                    type="password" 
                    id="password"
                    class="form-input ps-5"
                    placeholder="Ingresa tu nueva contraseña"
                    required 
                  />
                </div>
              </div>

              <div class="input-group">
                <label for="password_confirmation" class="input-label d-none">Confirmar Contraseña</label>
                <div class="input-wrapper">
                  <i class="pi pi-shield input-icon"></i>
                  <InputText 
                    v-model="password_confirmation" 
                    type="password" 
                    id="password_confirmation"
                    class="form-input ps-5"
                    placeholder="Confirma tu nueva contraseña"
                    required 
                  />
                </div>
              </div>

              <!-- Error Messages -->
              <div v-if="errors.password" class="error-message">
                <i class="pi pi-exclamation-triangle message-icon"></i>
                <span>{{ errors.password[0] }}</span>
              </div>
              
              <div v-if="errors.password_confirmation" class="error-message">
                <i class="pi pi-exclamation-triangle message-icon"></i>
                <span>{{ errors.password_confirmation[0] }}</span>
              </div>

              <button type="submit" class="btn-primary" :disabled="loading">
                <i class="pi pi-spinner pi-spin" v-if="loading"></i>
                <i class="pi pi-shield" v-else></i>
                <span>{{ loading ? 'Estableciendo...' : 'Establecer Contraseña' }}</span>
              </button>
            </form>

            <div class="divider">
              <span>o</span>
            </div>

            <router-link to="/login" class="link-primary">
              <i class="pi pi-arrow-left"></i>
              <span>Volver al Inicio de Sesión</span>
            </router-link>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue';
import axios from 'axios';
import { validatePassword, passwordRequirementsMessage } from '@/js/validations/password';
import { useRoute, useRouter } from 'vue-router';
import InputText from 'primevue/inputtext';
import logo from '@/assets/logo.png';

const route = useRoute();
const router = useRouter();
const userId = route.query.user_id;

const password = ref('');
const password_confirmation = ref('');
const errors = ref({});
const loading = ref(false);

const setPassword = async () => {
    errors.value = {};
    if (!validatePassword(password.value)) {
        errors.value.password = [passwordRequirementsMessage];
    }
    if (password.value !== password_confirmation.value) {
        errors.value.password_confirmation = ['Las contraseñas no coinciden'];
    }
    if (Object.keys(errors.value).length > 0) {
        return;
    }
    
    loading.value = true;
    try {
        await axios.post('/api/set-password', {
            user_id: userId,
            password: password.value,
            password_confirmation: password_confirmation.value,
        });
        errors.value = {};
        alert('¡Contraseña establecida con éxito! Ahora puedes iniciar sesión.');
        router.push('/login');
    } catch (error) {
        errors.value = error.response?.data?.errors || {};
        const message =
            errors.value.password?.[0] ||
            error.response?.data?.message ||
            'No se pudo establecer la contraseña. Por favor, intenta de nuevo.';
        alert(message);
    } finally {
        loading.value = false;
    }
};
</script>

<style scoped>
/* Additional styles specific to set-password only */
.hero-title {
  animation: fadeInUp 0.8s ease-out;
}

.auth-hero-content {
  animation: slideInLeft 0.8s ease-out;
}

.auth-form-container {
  animation: slideInRight 0.8s ease-out;
}
</style>