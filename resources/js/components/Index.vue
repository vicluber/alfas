<template>
  <div class="landing-container" v-if="!userStore.isLoggedIn">
    <div class="landing-background">
      <div class="landing-content">
        <!-- Hero Section -->
        <div class="hero-section">
          <div class="hero-content">
            <div class="logo-container">
              <img :src="logo" alt="Alfas Logo" class="logo" />
            </div>
            
            <div class="welcome-content">
              <h1 class="welcome-title">
                <span class="title-highlight">Bienvenido</span> a Alfas
              </h1>
              <p class="welcome-subtitle">
                Tu plataforma de turismo inteligente para descuentos exclusivos y experiencias únicas
              </p>
            </div>
            
            <div class="features-grid">
              
              <div class="feature-card">
                <div class="feature-icon">
                  <i class="pi pi-percentage"></i>
                </div>
                <h3 class="feature-title">Descuentos Exclusivos</h3>
                <p class="feature-description">Accede a ofertas especiales con el plan de ahorro infinito</p>
              </div>
              
            </div>
            
            <!-- Action Buttons -->
            <div class="action-section">
              <div class="action-buttons">
                <button class="login-btn" @click="showLogin">
                  <i class="pi pi-sign-in"></i>
                  <span>Iniciar Sesión</span>
                </button>
                <button class="register-btn" @click="showRegister">
                  <i class="pi pi-user-plus"></i>
                  <span>Registrarse</span>
                </button>
              </div>
              
              <div class="additional-links">
                <a href="https://alfas.com.ar/terminos-y-condiciones.html" class="terms-link" target="_blank">
                  <i class="pi pi-file-text"></i>
                  <span>Términos y Condiciones</span>
                </a>
              </div>
            </div>
          </div>
        </div>
        
        <!-- Floating Elements -->
        <div class="floating-elements">
          <div class="floating-element element-1">
            <i class="pi pi-star"></i>
          </div>
          <div class="floating-element element-2">
            <i class="pi pi-heart"></i>
          </div>
          <div class="floating-element element-3">
            <i class="pi pi-compass"></i>
          </div>
          <div class="floating-element element-4">
            <i class="pi pi-globe"></i>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useUserStore } from '@/js/stores/user'
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import logo from '@/assets/logo.png';
import { roles } from '@/js/enums/roles.js'

const userStore = useUserStore()
const router = useRouter()
const loading = ref(true)
function showLogin() {
    router.push('/login')
}
function showRegister() {
    router.push('/register')
}
onMounted(() => {
    if (userStore.role === roles.admin.value) {
        router.push('/admin')
    } else if (userStore.role === roles.agency_user.value) {
        router.push('/sales')
    } else if (userStore.role === roles.host_user.value) {
        router.push('/host')
    } else if (userStore.role === roles.business_user.value) {
        router.push('/business')
    } else if (userStore.role === roles.tourist.value) {
        router.push('/tourist')
    } else if (userStore.role === roles.external_user.value) {
        router.push('/external')
    }
})
</script>

<style lang="scss" scoped>
// All styles are now in landing.scss - no component-specific styles needed
</style>

