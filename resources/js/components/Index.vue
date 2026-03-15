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
                Tu plataforma de descuentos exclusivos y experiencias únicas.
              </p>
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
                <button v-if="installPrompt" class="terms-link install-link" @click="installApp">
                  <i class="pi pi-download"></i>
                  <span>Instalar app</span>
                </button>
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

const installPrompt = ref(null)

function showLogin() {
    router.push('/login')
}
function showRegister() {
    router.push('/register')
}

const installApp = async () => {
    if (!installPrompt.value) return
    installPrompt.value.prompt()
    const { outcome } = await installPrompt.value.userChoice
    if (outcome === 'accepted') {
        installPrompt.value = null
    }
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
    } else if (userStore.role === roles.client.value) {
        router.push('/client')
    } else if (userStore.role === roles.external_user.value) {
        router.push('/external')
    }

    window.addEventListener('beforeinstallprompt', (e) => {
        e.preventDefault()
        installPrompt.value = e
    })

    window.addEventListener('appinstalled', () => {
        installPrompt.value = null
    })
})
</script>

<style lang="scss" scoped>
// All styles are now in landing.scss - no component-specific styles needed
</style>

