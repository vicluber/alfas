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
                  <i class="pi pi-map"></i>
                </div>
                <h3 class="feature-title">Explora el Mundo</h3>
                <p class="feature-description">Descubre destinos increíbles con ofertas exclusivas</p>
              </div>
              
              <div class="feature-card">
                <div class="feature-icon">
                  <i class="pi pi-percentage"></i>
                </div>
                <h3 class="feature-title">Descuentos Exclusivos</h3>
                <p class="feature-description">Accede a ofertas especiales solo para miembros</p>
              </div>
              
              <div class="feature-card">
                <div class="feature-icon">
                  <i class="pi pi-users"></i>
                </div>
                <h3 class="feature-title">Comunidad Global</h3>
                <p class="feature-description">Conecta con viajeros de todo el mundo</p>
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

<style scoped>
/* Main Container */
.landing-container {
  min-height: 100vh;
  overflow: hidden;
}

.landing-background {
  min-height: 100vh;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
}

.landing-background::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="landing-pattern" width="50" height="50" patternUnits="userSpaceOnUse"><circle cx="25" cy="25" r="2" fill="rgba(255,255,255,0.1)"/><circle cx="10" cy="10" r="1" fill="rgba(255,255,255,0.05)"/><circle cx="40" cy="15" r="1.5" fill="rgba(255,255,255,0.08)"/></pattern></defs><rect width="100" height="100" fill="url(%23landing-pattern)"/></svg>');
  opacity: 0.3;
}

.landing-content {
  max-width: 1000px;
  width: 100%;
  position: relative;
  z-index: 1;
}

/* Hero Section */
.hero-section {
  text-align: center;
  color: white;
  animation: fadeInUp 1s ease-out;
}

.logo-container {
  margin-bottom: 3rem;
  animation: logoGlow 3s ease-in-out infinite;
}

.logo {
  height: 120px;
  width: auto;
  filter: drop-shadow(0 10px 30px rgba(255, 255, 255, 0.3));
}

/* Welcome Content */
.welcome-content {
  margin-bottom: 4rem;
}

.welcome-title {
  font-size: 3.5rem;
  font-weight: 800;
  margin-bottom: 1.5rem;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  line-height: 1.2;
}

.title-highlight {
  background: linear-gradient(45deg, #ffd700, #ffed4a);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  text-shadow: none;
}

.welcome-subtitle {
  font-size: 1.4rem;
  opacity: 0.9;
  line-height: 1.6;
  max-width: 600px;
  margin: 0 auto;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Features Grid */
.features-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 2rem;
  margin-bottom: 4rem;
  padding: 0 2rem;
}

.feature-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border-radius: 20px;
  padding: 2rem;
  border: 1px solid rgba(255, 255, 255, 0.2);
  transition: all 0.4s ease;
  animation: cardFloat 6s ease-in-out infinite;
}

.feature-card:nth-child(2) {
  animation-delay: 2s;
}

.feature-card:nth-child(3) {
  animation-delay: 4s;
}

.feature-card:hover {
  transform: translateY(-10px);
  background: rgba(255, 255, 255, 0.15);
  border-color: rgba(255, 215, 0, 0.5);
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.2);
}

.feature-icon {
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #ffd700 0%, #ffed4a 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 1.5rem;
  font-size: 2rem;
  color: #2c3e50;
  box-shadow: 0 10px 30px rgba(255, 215, 0, 0.3);
}

.feature-title {
  font-size: 1.3rem;
  font-weight: 700;
  margin-bottom: 1rem;
  color: white;
}

.feature-description {
  font-size: 1rem;
  opacity: 0.9;
  line-height: 1.5;
  margin: 0;
}

/* Action Section */
.action-section {
  max-width: 500px;
  margin: 0 auto;
}

.action-buttons {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1.5rem;
  margin-bottom: 2rem;
}

.login-btn, .register-btn {
  padding: 1.25rem 2rem;
  border: none;
  border-radius: 16px;
  font-size: 1.1rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
  text-decoration: none;
}

.login-btn {
  background: rgba(255, 255, 255, 0.15);
  color: white;
  border: 2px solid rgba(255, 255, 255, 0.3);
  backdrop-filter: blur(10px);
}

.login-btn:hover {
  background: rgba(255, 255, 255, 0.25);
  border-color: rgba(255, 215, 0, 0.6);
  transform: translateY(-3px);
  box-shadow: 0 15px 40px rgba(0, 0, 0, 0.2);
}

.register-btn {
  background: linear-gradient(135deg, #ffd700 0%, #ffed4a 100%);
  color: #2c3e50;
  box-shadow: 0 8px 25px rgba(255, 215, 0, 0.4);
}

.register-btn:hover {
  background: linear-gradient(135deg, #ffed4a 0%, #ffd700 100%);
  transform: translateY(-3px);
  box-shadow: 0 15px 40px rgba(255, 215, 0, 0.5);
}

.additional-links {
  text-align: center;
}

.terms-link {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  color: rgba(255, 255, 255, 0.8);
  text-decoration: none;
  font-size: 0.9rem;
  font-weight: 500;
  transition: all 0.3s ease;
  padding: 0.75rem 1rem;
  border-radius: 8px;
}

.terms-link:hover {
  color: #ffd700;
  background: rgba(255, 255, 255, 0.1);
  transform: translateY(-1px);
  text-decoration: none;
}

/* Floating Elements */
.floating-elements {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  pointer-events: none;
}

.floating-element {
  position: absolute;
  width: 60px;
  height: 60px;
  background: rgba(255, 215, 0, 0.2);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.5rem;
  color: rgba(255, 215, 0, 0.6);
  animation: floatAround 20s linear infinite;
}

.element-1 {
  top: 10%;
  left: 10%;
  animation-delay: 0s;
}

.element-2 {
  top: 20%;
  right: 15%;
  animation-delay: 5s;
}

.element-3 {
  bottom: 30%;
  left: 8%;
  animation-delay: 10s;
}

.element-4 {
  bottom: 15%;
  right: 20%;
  animation-delay: 15s;
}

/* Animations */
@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(50px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes logoGlow {
  0%, 100% {
    filter: drop-shadow(0 10px 30px rgba(255, 255, 255, 0.3));
  }
  50% {
    filter: drop-shadow(0 15px 40px rgba(255, 215, 0, 0.4));
  }
}

@keyframes cardFloat {
  0%, 100% {
    transform: translateY(0px);
  }
  50% {
    transform: translateY(-10px);
  }
}

@keyframes floatAround {
  0% {
    transform: translateY(0px) rotate(0deg);
    opacity: 0.3;
  }
  25% {
    transform: translateY(-20px) rotate(90deg);
    opacity: 0.6;
  }
  50% {
    transform: translateY(-10px) rotate(180deg);
    opacity: 0.4;
  }
  75% {
    transform: translateY(-30px) rotate(270deg);
    opacity: 0.7;
  }
  100% {
    transform: translateY(0px) rotate(360deg);
    opacity: 0.3;
  }
}

/* Mobile Responsive */
@media (max-width: 768px) {
  .landing-background {
    padding: 1rem;
  }
  
  .welcome-title {
    font-size: 2.5rem;
  }
  
  .welcome-subtitle {
    font-size: 1.2rem;
  }
  
  .logo {
    height: 80px;
  }
  
  .features-grid {
    grid-template-columns: 1fr;
    gap: 1.5rem;
    padding: 0 1rem;
  }
  
  .feature-card {
    padding: 1.5rem;
  }
  
  .feature-icon {
    width: 60px;
    height: 60px;
    font-size: 1.5rem;
  }
  
  .action-buttons {
    grid-template-columns: 1fr;
    gap: 1rem;
  }
  
  .floating-element {
    width: 40px;
    height: 40px;
    font-size: 1rem;
  }
}

@media (max-width: 480px) {
  .welcome-title {
    font-size: 2rem;
  }
  
  .welcome-subtitle {
    font-size: 1rem;
  }
  
  .logo {
    height: 60px;
  }
  
  .features-grid {
    margin-bottom: 3rem;
  }
  
  .feature-card {
    padding: 1rem;
  }
}
</style>

