<template>
  <div class="client-dashboard-wrapper">
    <!-- With Active Plan: Show Tourist-style dashboard -->
    <div v-if="planStatus.is_currently_active" class="dashboard-container">
      <div class="dashboard-content">
        
        <!-- Dashboard Header -->
        <div class="dashboard-header">
          <div class="dashboard-header-content">
            <div class="dashboard-header-icon">
              <i class="pi pi-compass"></i>
            </div>
            <h1 class="dashboard-title">Explorar</h1>
            <p class="dashboard-subtitle">Descubre negocios locales y el mercado global</p>
          </div>
        </div>

        <!-- Creative Tab Switching -->
        <div class="tab-switcher">
          <div class="tab-container">
            <div 
              class="tab-item"
              :class="{ active: activeView === 'businesses' }"
              @click="activeView = 'businesses'"
            >
              <div class="tab-icon">
                <i class="pi pi-shop"></i>
              </div>
              <div class="tab-content">
                <h3 class="tab-title">Alfas</h3>
                <p class="tab-description">Aprovecha tu plan de ahorro infinito</p>
              </div>
              <div class="tab-indicator"></div>
            </div>
            
            <div 
              class="tab-item"
              :class="{ active: activeView === 'market' }"
              @click="activeView = 'market'"
            >
              <div class="tab-icon">
                <i class="pi pi-globe"></i>
              </div>
              <div class="tab-content">
                <h3 class="tab-title">Marketplace</h3>
                <p class="tab-description">Reventa</p>
              </div>
              <div class="tab-indicator"></div>
            </div>
          </div>
        </div>

        <!-- Dashboard Body -->
        <div class="dashboard-body">
          
          <!-- Businesses View -->
          <div v-if="activeView === 'businesses'" class="view-content">
            <div class="modern-card">
              <div class="modern-card-header">
                <i class="pi pi-shop"></i>
                <h3>Negocios Disponibles</h3>
              </div>
              <div class="modern-card-body">
                <div class="content-grid">
                  <router-link
                    v-for="business in businesses"
                    :key="business.id"
                    :to="`/client/business/${business.id}/products`"
                    class="grid-item business-link"
                  >
                    <div class="business-card">
                      <div class="business-logo-container">
                        <img
                          v-if="business.logo"
                          :src="`/storage/${business.logo.file_path}`"
                          :alt="`${business.name} logo`"
                          class="business-logo"
                        />
                        <div v-else class="business-logo-placeholder">
                          <i class="pi pi-shop"></i>
                        </div>
                      </div>
                      <div class="business-info">
                        <h5 class="business-name">{{ business.name }}</h5>
                        <div class="business-action">
                          <i class="pi pi-arrow-right"></i>
                          Ver Productos
                        </div>
                      </div>
                    </div>
                  </router-link>
                </div>
              </div>
            </div>
          </div>

          <!-- Market View -->
          <div v-else class="view-content">
            <MarketProducts />
          </div>
          
        </div>
      </div>
    </div>

    <!-- Without Active Plan: Show External-style dashboard with plan purchase -->
    <div v-else class="external-dashboard">
      <!-- Hero Section with Plan Card -->
      <div class="hero-section">
        <div class="hero-content">
          <div class="hero-text">
            <h1 class="hero-title">
              <i class="pi pi-star hero-icon"></i>
              Descubre el Mundo con Alfas
            </h1>
            <p class="hero-subtitle">
              Accede a descuentos exclusivos y vive experiencias únicas en tus destinos favoritos
            </p>
          </div>
          <div class="plan-section">
            <AlfasPlanCard @purchase="handlePlanPurchase" />
          </div>
        </div>
      </div>

      <!-- Global Marketplace Section -->
      <div class="marketplace-section">
        <div class="marketplace-container">
          <div class="section-header">
            <div class="section-header-content">
              <h2 class="section-title">
                <i class="pi pi-shopping-bag section-icon"></i>
                Marketplace Global de Descuentos
              </h2>
              <p class="section-subtitle">
                Descubre ofertas exclusivas de otros usuarios o encuentra el descuento perfecto para tu próximo viaje
              </p>
            </div>
          </div>


          <!-- Marketplace Products Grid -->
          <div class="marketplace-grid">
            <MarketProducts />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useToast } from 'primevue/usetoast'
import { useUserStore } from '@/js/stores/user'
import { useBusinessStore } from '@/js/stores/business'
import { useCityStore } from '@/js/stores/city'
import { storeToRefs } from 'pinia'
import api from '@/js/services/api'
import AlfasPlanCard from '@/js/components/common/AlfasPlanCard.vue'
import MarketProducts from '@/js/components/common/MarketProducts.vue'

const toast = useToast()
const userStore = useUserStore()
const businessStore = useBusinessStore()
const cityStore = useCityStore()
const { email } = storeToRefs(userStore)

// Plan status management
const planStatus = ref({ has_plan: false, is_currently_active: false })
const planStatusLoading = ref(false)

const fetchPlanStatus = async () => {
  if (!email.value) return
  
  planStatusLoading.value = true
  try {
    console.log(email.value)
    const response = await api.checkPlanStatus(email.value)
    planStatus.value = response.data
    console.log(planStatus.value)
  } catch (error) {
    console.error('Error fetching plan status:', error)
    planStatus.value = { has_plan: false, is_currently_active: false }
  } finally {
    planStatusLoading.value = false
  }
}

// Tourist-style features (when plan is active)
const businesses = computed(() => businessStore.businesses)
const activeView = ref('businesses')

// External-style features (when no active plan) - filters handled by MarketProducts component

// Actions
const handlePlanPurchase = (planData) => {
  toast.add({
    severity: 'info',
    summary: 'Plan de Compra',
    detail: `Procesando compra del plan: $${planData.price}/${planData.period}`,
    life: 3000
  })
}


onMounted(async () => {
  await fetchPlanStatus()
  await cityStore.loadCities()
  // Load businesses if plan is active (replaces hydrateStores logic)
  if (planStatus.value.is_currently_active) {
    await businessStore.loadBusinessesForCity()
  }
})
</script>

<style scoped>
/* Tourist-style Dashboard Styles (when plan is active) */

/* Creative Tab Switcher */
.tab-switcher {
  margin: 2rem 0 3rem;
  display: flex;
  justify-content: center;
}

.tab-container {
  display: flex;
  gap: 1.5rem;
  max-width: 800px;
  width: 100%;
  
  @media (max-width: 768px) {
    flex-direction: column;
    gap: 1rem;
  }
}

.tab-item {
  flex: 1;
  background: white;
  border-radius: 20px;
  padding: 2rem;
  cursor: pointer;
  position: relative;
  overflow: hidden;
  transition: all 0.4s ease;
  border: 2px solid rgba(50, 145, 161, 0.1);
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  
  &:hover {
    transform: translateY(-5px);
    box-shadow: 0 15px 40px rgba(50, 145, 161, 0.2);
  }
  
  &.active {
    background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
    color: white;
    transform: translateY(-3px);
    box-shadow: 0 12px 35px rgba(50, 145, 161, 0.3);
    
    .tab-indicator {
      opacity: 1;
      transform: translateY(0);
    }
  }
}

.tab-icon {
  text-align: center;
  margin-bottom: 1.5rem;
  
  i {
    font-size: 3rem;
    color: #3291a1;
    transition: all 0.3s ease;
  }
  
  .tab-item.active & i {
    color: white;
    transform: scale(1.1);
  }
}

.tab-content {
  text-align: center;
}

.tab-title {
  font-size: 1.4rem;
  font-weight: 700;
  margin-bottom: 0.5rem;
  color: #2c3e50;
  transition: color 0.3s ease;
  
  .tab-item.active & {
    color: white;
  }
}

.tab-description {
  font-size: 0.9rem;
  color: #6c757d;
  margin: 0;
  transition: color 0.3s ease;
  
  .tab-item.active & {
    color: rgba(255, 255, 255, 0.9);
  }
}

.tab-indicator {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 4px;
  background: linear-gradient(90deg, #ffd700, #ffed4a);
  opacity: 0;
  transform: translateY(-4px);
  transition: all 0.3s ease;
  border-radius: 20px 20px 0 0;
}

/* View Content Animation */
.view-content {
  animation: fadeInUp 0.6s ease-out;
}

/* Business Cards */
.business-link {
  text-decoration: none;
  color: inherit;
}

.business-card {
  background: white;
  border-radius: 16px;
  overflow: hidden;
  transition: all 0.3s ease;
  border: 1px solid rgba(50, 145, 161, 0.1);
  box-shadow: 0 4px 15px rgba(50, 145, 161, 0.1);
  height: 100%;
  display: flex;
  flex-direction: column;
  
  &:hover {
    transform: translateY(-5px);
    box-shadow: 0 10px 25px rgba(50, 145, 161, 0.2);
    
    .business-action {
      background: #3291a1;
      color: white;
      
      i {
        transform: translateX(5px);
      }
    }
  }
}

.business-logo-container {
  height: 160px;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  overflow: hidden;
}

.business-logo {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.3s ease;
  
  .business-card:hover & {
    transform: scale(1.05);
  }
}

.business-logo-placeholder {
  width: 80px;
  height: 80px;
  background: rgba(50, 145, 161, 0.1);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  
  i {
    font-size: 2rem;
    color: #3291a1;
  }
}

.business-info {
  padding: 1.5rem;
  flex: 1;
  display: flex;
  flex-direction: column;
}

.business-name {
  font-size: 1.2rem;
  font-weight: 700;
  color: #2c3e50;
  margin-bottom: 1rem;
  text-align: center;
}

.business-action {
  background: rgba(50, 145, 161, 0.1);
  color: #3291a1;
  padding: 0.75rem 1rem;
  border-radius: 10px;
  font-size: 0.9rem;
  font-weight: 600;
  text-align: center;
  transition: all 0.3s ease;
  margin-top: auto;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  
  i {
    transition: transform 0.3s ease;
  }
}

/* External-style Dashboard Styles (when no active plan) */

/* Main Container */
.external-dashboard {
  min-height: 100vh;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
}

/* Hero Section */
.hero-section {
  padding: 2rem 2rem 3rem;
  position: relative;
  overflow: hidden;
}

.hero-section::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="grid" width="10" height="10" patternUnits="userSpaceOnUse"><path d="M 10 0 L 0 0 0 10" fill="none" stroke="rgba(255,255,255,0.1)" stroke-width="0.5"/></pattern></defs><rect width="100" height="100" fill="url(%23grid)"/></svg>');
  opacity: 0.3;
}

.hero-content {
  max-width: 1200px;
  margin: 0 auto;
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 4rem;
  align-items: center;
  position: relative;
  z-index: 1;
}

.hero-text {
  color: white;
  animation: slideInLeft 0.8s ease-out;
}

.hero-title {
  font-size: 3.5rem;
  font-weight: 800;
  margin-bottom: 1.5rem;
  line-height: 1.2;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
}

.hero-icon {
  color: #ffd700;
  margin-right: 1rem;
  text-shadow: 0 2px 10px rgba(255, 215, 0, 0.5);
}

.hero-subtitle {
  font-size: 1.3rem;
  opacity: 0.95;
  line-height: 1.6;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

.plan-section {
  animation: slideInRight 0.8s ease-out;
}

/* Marketplace Section */
.marketplace-section {
  background: #f8f9fa;
  min-height: 60vh;
  position: relative;
}

.marketplace-section::before {
  content: '';
  position: absolute;
  top: -50px;
  left: 0;
  right: 0;
  height: 100px;
  background: linear-gradient(135deg, #3291a1 0%, #f8f9fa 100%);
  clip-path: polygon(0 50px, 100% 0, 100% 100%, 0 100%);
}

.marketplace-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 5rem 2rem 2rem;
  position: relative;
  z-index: 1;
}

/* Section Header */
.section-header {
  text-align: center;
  margin-bottom: 4rem;
}

.section-header-content {
  max-width: 600px;
  margin: 0 auto;
}

.section-title {
  font-size: 2.5rem;
  color: #2c3e50;
  font-weight: 700;
  margin-bottom: 1rem;
  position: relative;
}

.section-icon {
  color: #3291a1;
  margin-right: 1rem;
}

.section-subtitle {
  font-size: 1.1rem;
  color: #6c757d;
  line-height: 1.6;
  margin: 0;
}


/* Products Grid */
.marketplace-grid {
  animation: fadeInUp 0.8s ease-out;
}

.products-container {
  margin-bottom: 3rem;
}

.product-wrapper {
  height: 100%;
  animation: fadeInUp 0.6s ease-out;
  transition: transform 0.3s ease;
}

.product-wrapper:hover {
  transform: translateY(-5px);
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

/* Grid Layout for smaller screens */
@media (max-width: 1024px) {
  .hero-content {
    grid-template-columns: 1fr;
    gap: 3rem;
    text-align: center;
  }
  
  .hero-title {
    font-size: 2.8rem;
  }
}

@media (max-width: 768px) {
  .hero-section {
    padding: 1.5rem 1rem 2rem;
  }
  
  .hero-title {
    font-size: 2.2rem;
  }
  
  .hero-subtitle {
    font-size: 1.1rem;
  }
  
  .marketplace-container {
    padding: 2rem 1rem 1rem;
  }
  
  .section-title {
    font-size: 2rem;
  }
  
}
</style>