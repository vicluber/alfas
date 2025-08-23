<template>
  <div class="auth-container" v-if="!userStore.isLoggedIn">
    <div class="general-background">
      <div class="auth-content">
        <!-- Left Side - Hero -->
        <div class="auth-hero">
          <div class="auth-hero-content">
            <div class="logo-container logo-container--hero">
              <img :src="logo" alt="Alfas Logo" class="logo logo--auth" />
            </div>
            <h1 class="hero-title">
              <span class="title-highlight">Bienvenido</span> de nuevo
            </h1>
            <p class="hero-subtitle">
              Descubre el mundo con descuentos exclusivos y vive experiencias únicas
            </p>
            
            <div class="hero-features">
              <div class="feature-item">
                <i class="pi pi-check-circle"></i>
                <span>Acceso instantáneo a ofertas</span>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle"></i>
                <span>Experiencias personalizadas</span>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle"></i>
                <span>Comunidad global de viajeros</span>
              </div>
            </div>
          </div>
        </div>

        <!-- Right Side - Login Form -->
        <div class="auth-form-section">
          <div class="auth-form-container">
            <div class="form-header">
              <h2 class="form-title">Iniciar Sesión</h2>
              <p class="form-subtitle">Accede a tu cuenta para continuar tu aventura</p>
            </div>

            <!-- Success Message -->
            <div v-if="emailVerified" class="success-message">
              <i class="pi pi-check-circle message-icon"></i>
              <span>¡Correo verificado exitosamente! Ahora puedes iniciar sesión.</span>
            </div>

            <!-- Login Form -->
            <form @submit.prevent="login" class="login-form">
              <div class="input-group">
                <label for="email" class="input-label">Email</label>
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
                <i class="pi pi-exclamation-triangle message-icon"></i>
                <span>{{ error }}</span>
              </div>

              <!-- Submit Button -->
              <button type="submit" class="btn-primary" :disabled="loading">
                <i v-if="loading" class="pi pi-spinner pi-spin"></i>
                <i v-else class="pi pi-sign-in"></i>
                <span>{{ loading ? 'Iniciando...' : 'Iniciar Sesión' }}</span>
              </button>
            </form>

            <!-- Additional Links -->
            <div class="form-footer">
              <div class="auth-links">
                <router-link to="/forgot-password" class="link-primary">
                  <i class="pi pi-question-circle"></i>
                  ¿Olvidaste tu contraseña?
                </router-link>
                <div class="divider w-100">
                <span>o</span>
              </div>
                <div class="register-section">
                  <span> <router-link to="/register" class="link-primary">
                    <i class="pi pi-user-plus"></i>
                    Registrate. Si no tienes cuenta
                  </router-link></span>
                  
                </div>
              </div>
              
              <div class="divider">
                <span>o</span>
              </div>
              
              <router-link to="/" class="link-primary">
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
// Component-specific styles only
.register-section {
  margin-top: $spacing-2xl;
  padding-top: $spacing-lg;
  border-top: 1px solid $border-light;
  color: $text-muted;
  font-size: $font-size-sm;
  text-align: center;
}

.register-section span {
  margin-right: $spacing-sm;
}
</style>
