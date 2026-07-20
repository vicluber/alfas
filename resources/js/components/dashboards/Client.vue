<template>
  <div class="client-dashboard-wrapper">
    <!-- Pending marketplace voucher: persistent banner shown in EVERY plan state -->
    <div v-if="pendingMarketplacePurchases.length > 0" class="voucher-banner">
      <MarketplacePurchaseVoucher
        :purchases="pendingMarketplacePurchases"
        @use="onUsePurchase"
      />
    </div>

    <!-- With Active or Scheduled Plan: Show Tourist-style dashboard -->
    <div v-if="planStatus.is_currently_active || planStatus.status === 'scheduled'" class="dashboard-container">
      <div class="dashboard-content">

        <!-- Scheduled Plan Countdown Banner -->
        <div v-if="planScheduled && countdown" class="scheduled-plan-banner">
          <i class="pi pi-clock"></i>
          <span>Tu plan comienza en {{ countdown }}</span>
        </div>

        <!-- Button Toggle Switcher -->
        <div class="view-switcher">
          <div class="btn-group-toggle">
            <button
              class="toggle-btn"
              :class="{ active: activeView === 'businesses' }"
              @click="activeView = 'businesses'"
            >
              <i class="pi pi-shop"></i>
              <span>Alfas</span>
            </button>

            <button
              class="toggle-btn"
              :class="{ active: activeView === 'market' }"
              @click="activeView = 'market'"
            >
              <i class="pi pi-globe"></i>
              <span>Rincón de Descuentos</span>
            </button>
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
                  <component
                    v-for="business in businesses"
                    :key="business.id"
                    :is="planScheduled ? 'div' : 'router-link'"
                    :to="planScheduled ? undefined : `/client/business/${business.id}/products`"
                    :class="['grid-item', 'business-link', { 'business-disabled': planScheduled }]"
                  >
                    <div :class="['business-card', { 'disabled': planScheduled }]">
                      <div class="business-logo-container">
                        <img
                          v-if="business.logo"
                          :src="business.logo.full_url"
                          :alt="`${business.name} logo`"
                          class="business-logo"
                        />
                        <div v-else class="business-logo-placeholder">
                          <i class="pi pi-shop"></i>
                        </div>
                      </div>
                      <div class="business-info">
                        <h5 class="business-name">{{ business.name }}</h5>
                        <p v-if="business.address" class="business-address">
                          <i class="pi pi-map-marker"></i>
                          {{ business.address }}
                        </p>
                        <div class="business-action">
                          <i class="pi pi-arrow-right"></i>
                          {{ planScheduled ? 'Disponible pronto' : 'Ver Productos' }}
                        </div>
                      </div>
                    </div>
                  </component>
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

    <!-- Scheduled Plan: Show countdown to plan start -->
    <div v-else-if="planStatus.status === 'scheduled'" class="external-dashboard">
      <div class="hero-section">
        <div class="hero-content">
          <div class="hero-text">
            <h1 class="hero-title">
              <i class="pi pi-calendar-clock hero-icon"></i>
              Tu plan está programado
            </h1>
            <p class="hero-subtitle">
              Tu plan de <strong>{{ planStatus.plan?.alfa_module?.name || 'Alfas' }}</strong>
              comenzará el <strong>{{ formatDate(planStatus.plan?.starting_at) }}</strong>
            </p>
          </div>
          <div class="plan-section">
            <div class="scheduled-plan-card">
              <div class="scheduled-plan-icon">
                <i class="pi pi-clock"></i>
              </div>
              <div class="scheduled-plan-info">
                <h3>{{ planStatus.plan?.alfa_module?.name || 'Plan Alfas' }}</h3>
                <div class="scheduled-plan-dates">
                  <div class="date-item">
                    <i class="pi pi-play"></i>
                    <span>Inicia: {{ formatDate(planStatus.plan?.starting_at) }}</span>
                  </div>
                  <div class="date-item">
                    <i class="pi pi-stop"></i>
                    <span>Finaliza: {{ formatDate(planStatus.plan?.ending_at) }}</span>
                  </div>
                  <div class="date-item" v-if="planStatus.plan?.city">
                    <i class="pi pi-map-marker"></i>
                    <span>Destino: {{ planStatus.plan.city.name }}</span>
                  </div>
                </div>
                <p class="scheduled-plan-message">
                  Mientras tanto, explora el rincón de descuentos disponibles para todos.
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Global Marketplace Section for Scheduled Plans -->
      <div class="marketplace-section">
        <div class="marketplace-container">
          <div class="section-header">
            <div class="section-header-content">
              <div class="marketplace-divider">
                <span class="divider-text" @click="scrollToFilters">
                  <i class="pi pi-shopping-bag"></i>
                  Explora el rincón de descuentos
                  <i class="pi pi-arrow-down"></i>
                </span>
              </div>
            </div>
          </div>

          <!-- Marketplace Products Grid -->
          <div class="marketplace-grid">
            <MarketProducts ref="marketProductsRef" />
          </div>
        </div>
      </div>
    </div>

    <!-- Without Active Plan: Show External-style dashboard with plan purchase -->
    <div v-else class="external-dashboard">
      <!-- Hero Section -->
      <div class="hero-section">
        <div class="hero-content">
          <div class="hero-text">
            <h1 class="hero-title">
              <i class="pi pi-star hero-icon"></i>
              Ahorra con Alfas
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
              <div class="marketplace-divider">
                <span class="divider-text" @click="scrollToFilters">
                  <i class="pi pi-shopping-bag"></i>
                  O solo escrolea el rincón de descuentos
                  <i class="pi pi-arrow-down"></i>
                </span>
              </div>
            </div>
          </div>


          <!-- Marketplace Products Grid -->
          <div class="marketplace-grid">
            <MarketProducts ref="marketProductsRef" />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useToast } from 'primevue/usetoast'
import { useUserStore } from '@/js/stores/user'
import { useBusinessStore } from '@/js/stores/business'
import { useCityStore } from '@/js/stores/city'
import { storeToRefs } from 'pinia'
import api from '@/js/services/api'
import AlfasPlanCard from '@/js/components/common/AlfasPlanCard.vue'
import MarketProducts from '@/js/components/common/MarketProducts.vue'
import MarketplacePurchaseVoucher from '@/js/components/dashboards/client-components/MarketplacePurchaseVoucher.vue'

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
    const response = await api.checkPlanStatus(email.value)
    planStatus.value = response.data
  } catch (error) {
    console.error('Error fetching plan status:', error)
    planStatus.value = { has_plan: false, is_currently_active: false }
  } finally {
    planStatusLoading.value = false
  }
}

// Format date for display
const formatDate = (dateString) => {
  if (!dateString) return '-'
  const date = new Date(dateString)
  return date.toLocaleDateString('es-ES', {
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  })
}

// Tourist-style features (when plan is active)
const businesses = computed(() => businessStore.businesses)
const activeView = ref('businesses')

// External-style features (when no active plan) - filters handled by MarketProducts component
const marketProductsRef = ref(null)

// Pending marketplace purchases — paid, not-yet-used marketplace products
const pendingMarketplacePurchases = ref([])

const fetchPendingMarketplacePurchase = async () => {
  try {
    const response = await api.getMyMarketplacePurchases()
    const all = response.data?.data ?? response.data
    pendingMarketplacePurchases.value = all.filter(p => !p.expires_at || new Date(p.expires_at) > new Date())
  } catch (error) {
    console.error('Error fetching marketplace purchases:', error)
  }
}

// Actions
const handlePlanPurchase = (planData) => {
  toast.add({
    severity: 'info',
    summary: 'Plan de Compra',
    detail: `Procesando compra del plan: $${planData.price}/${planData.period}`,
    life: 3000
  })
}

const onUsePurchase = async (purchase) => {
  try {
    await api.markPurchaseAsUsed(purchase.product.id)
    toast.add({
      severity: 'success',
      summary: 'Producto usado',
      detail: `Código ${purchase.reference_code} presentado correctamente.`,
      life: 4000,
    })
    await fetchPendingMarketplacePurchase()
  } catch (err) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: err.response?.data?.message || 'No se pudo marcar el producto como usado.',
      life: 3000,
    })
  }
}

const scrollToFilters = () => {
  if (marketProductsRef.value && marketProductsRef.value.filtersSection) {
    const element = marketProductsRef.value.filtersSection
    const elementPosition = element.getBoundingClientRect().top + window.pageYOffset
    const offsetPosition = elementPosition - 100

    window.scrollTo({
      top: offsetPosition,
      behavior: 'smooth'
    })
  }
}


// Computed for countdown timer
const planScheduled = computed(() => businessStore.planScheduled)
const planStartsAt = computed(() => businessStore.planStartsAt)

const now = ref(new Date())
let countdownInterval = null

const countdown = computed(() => {
  if (!planStartsAt.value) return null
  const start = new Date(planStartsAt.value)
  const diff = start - now.value

  if (diff <= 0) return null // Plan has started

  const days = Math.floor(diff / (1000 * 60 * 60 * 24))
  const hours = Math.floor((diff % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60))
  const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60))

  if (days > 0) {
    return `${days} día${days > 1 ? 's' : ''}, ${hours} hora${hours > 1 ? 's' : ''}`
  } else if (hours > 0) {
    return `${hours} hora${hours > 1 ? 's' : ''}, ${minutes} minuto${minutes > 1 ? 's' : ''}`
  } else {
    return `${minutes} minuto${minutes > 1 ? 's' : ''}`
  }
})

onMounted(async () => {
  await fetchPlanStatus()
  await cityStore.loadCities()
  // Load businesses if plan is active OR scheduled (replaces hydrateStores logic)
  if (planStatus.value.is_currently_active || planStatus.value.status === 'scheduled') {
    await businessStore.loadBusinessesForCity()
  }
  // Always check for pending marketplace purchases regardless of plan status
  await fetchPendingMarketplacePurchase()

  // Start countdown timer if plan is scheduled
  if (planScheduled.value) {
    countdownInterval = setInterval(() => {
      now.value = new Date()
      // Refresh page when countdown reaches zero
      if (countdown.value === null && planScheduled.value) {
        window.location.reload()
      }
    }, 60000) // Update every minute
  }
})

onUnmounted(() => {
  if (countdownInterval) {
    clearInterval(countdownInterval)
  }
})
</script>

<style scoped>
/* Scheduled Plan Card Styles */
.scheduled-plan-card {
  background: white;
  border-radius: 20px;
  padding: 2rem;
  box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
  max-width: 400px;
  animation: fadeInUp 0.6s ease-out;
}

.scheduled-plan-icon {
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 1.5rem;

  i {
    font-size: 2.5rem;
    color: white;
  }
}

.scheduled-plan-info {
  text-align: center;

  h3 {
    font-size: 1.5rem;
    font-weight: 700;
    color: #2c3e50;
    margin-bottom: 1.5rem;
  }
}

.scheduled-plan-dates {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
  margin-bottom: 1.5rem;
}

.date-item {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
  padding: 0.75rem 1rem;
  background: rgba(50, 145, 161, 0.1);
  border-radius: 10px;
  color: #3291a1;
  font-weight: 500;

  i {
    font-size: 1.1rem;
  }
}

.scheduled-plan-message {
  color: #6c757d;
  font-size: 0.95rem;
  line-height: 1.6;
  margin: 0;
  padding-top: 1rem;
  border-top: 1px solid #e9ecef;
}

@media (max-width: 768px) {
  .scheduled-plan-card {
    padding: 1.5rem;
    max-width: 100%;
  }

  .scheduled-plan-icon {
    width: 60px;
    height: 60px;

    i {
      font-size: 1.75rem;
    }
  }

  .scheduled-plan-info h3 {
    font-size: 1.25rem;
  }
}

/* Tourist-style Dashboard Styles (when plan is active) */

/* Button Toggle Switcher */
.view-switcher {
  margin-bottom: 1rem;
  display: flex;
  justify-content: center;
}

.btn-group-toggle {
  display: inline-flex;
  background: #f8f9fa;
  border-radius: 12px;
  padding: 0.5rem;
  box-shadow: 0 4px 20px rgba(50, 145, 161, 0.15);
  gap: 0.5rem;
}

.toggle-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
  padding: 0.875rem 2rem;
  border: 2px solid transparent;
  background: transparent;
  color: #6c757d;
  font-size: 1rem;
  font-weight: 600;
  cursor: pointer;
  border-radius: 8px;
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;

  i {
    font-size: 1.25rem;
    transition: all 0.3s ease;
  }

  span {
    transition: all 0.3s ease;
  }

  &:hover:not(.active) {
    background: rgba(50, 145, 161, 0.1);
    color: #3291a1;
    transform: translateY(-2px);
  }

  &.active {
    background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
    color: white;
    border-color: #3291a1;
    box-shadow: 0 6px 20px rgba(50, 145, 161, 0.3);

    i {
      transform: scale(1.1);
    }
  }

  &:active {
    transform: translateY(0);
  }
}

@media (max-width: 1024px) {
  .btn-group-toggle {
    width: 100%;
  }

  .toggle-btn {
    flex: 1;
  }
}

@media (max-width: 768px) {
  .toggle-btn {
    padding: 0.75rem 1.5rem;
    font-size: 0.9rem;

    i {
      font-size: 1.1rem;
    }
  }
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
  margin-bottom: 0.5rem;
  text-align: center;
}

.business-address {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.4rem;
  color: #6c757d;
  font-size: 0.85rem;
  margin-bottom: 1rem;
  text-align: center;

  i {
    color: #3291a1;
    font-size: 0.8rem;
  }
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

/* Persistent voucher banner (shown above the dashboard in every plan state) */
.voucher-banner {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  padding: 2.5rem 2rem;
  position: relative;
  overflow: hidden;
}

.voucher-banner::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="grid" width="10" height="10" patternUnits="userSpaceOnUse"><path d="M 10 0 L 0 0 0 10" fill="none" stroke="rgba(255,255,255,0.1)" stroke-width="0.5"/></pattern></defs><rect width="100" height="100" fill="url(%23grid)"/></svg>');
  opacity: 0.3;
}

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
  max-width: 800px;
  margin: 0 auto;
}

/* Marketplace Divider */
.marketplace-divider {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 2rem 0 3rem;

  &::before,
  &::after {
    content: '';
    flex: 1;
    height: 2px;
    background: linear-gradient(90deg, transparent, rgba(50, 145, 161, 0.3), transparent);
  }

  &::before {
    margin-right: 2rem;
  }

  &::after {
    margin-left: 2rem;
  }
}

.divider-text {
  display: inline-flex;
  align-items: center;
  gap: 0.75rem;
  padding: 1rem 2.5rem;
  background: linear-gradient(135deg, rgba(50, 145, 161, 0.1) 0%, rgba(50, 145, 161, 0.05) 100%);
  border: 2px solid rgba(50, 145, 161, 0.2);
  border-radius: 50px;
  font-size: 1.2rem;
  font-weight: 600;
  color: #3291a1;
  position: relative;
  overflow: hidden;
  transition: all 0.3s ease;
  box-shadow: 0 4px 15px rgba(50, 145, 161, 0.1);
  cursor: pointer;

  &::before {
    content: '';
    position: absolute;
    top: 0;
    left: -100%;
    width: 100%;
    height: 100%;
    background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.3), transparent);
    transition: left 0.5s ease;
  }

  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(50, 145, 161, 0.2);
    border-color: rgba(50, 145, 161, 0.4);

    &::before {
      left: 100%;
    }
  }

  i {
    font-size: 1.3rem;

    &.pi-arrow-down {
      animation: bounceDown 2s ease-in-out infinite;
    }
  }
}

@keyframes bounceDown {
  0%, 100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(5px);
  }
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
    padding: 4rem 1rem 1rem;
  }

  .section-title {
    font-size: 2rem;
  }

  .marketplace-divider {
    &::before,
    &::after {
      display: none;
    }
  }

  .divider-text {
    padding: 0.875rem 1.75rem;
    font-size: 1rem;
    gap: 0.5rem;

    i {
      font-size: 1.1rem;
    }
  }

}

/* Scheduled Plan Countdown Banner */
.scheduled-plan-banner {
  background: linear-gradient(135deg, #3291a1 0%, #2a7a87 100%);
  color: white;
  padding: 1rem 1.5rem;
  border-radius: 12px;
  text-align: center;
  margin-bottom: 1.5rem;
  font-weight: 500;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
  font-size: 1.1rem;
  box-shadow: 0 4px 15px rgba(50, 145, 161, 0.3);

  i {
    font-size: 1.3rem;
  }
}

/* Disabled Business Cards for Scheduled Plans */
.business-link.business-disabled {
  pointer-events: none;
  cursor: not-allowed;
}

.business-card.disabled {
  opacity: 0.6;
  filter: grayscale(40%);
  position: relative;

  &::after {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: rgba(255, 255, 255, 0.2);
    border-radius: inherit;
    pointer-events: none;
  }

  .business-action {
    color: #95a5a6;

    i {
      display: none;
    }
  }
}
</style>