<template>
  <div class="dashboard-container">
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
                  :to="`/tourist/business/${business.id}/products`"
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
</template>

<script setup>
import { computed, ref } from 'vue';
import { Button } from 'primevue';
import MarketProducts from '@/js/components/common/MarketProducts.vue';
import { useBusinessStore } from '@/js/stores/business';

const businessStore = useBusinessStore();
const businesses = computed(() => businessStore.businesses);
const activeView = ref('businesses');
</script>

<style scoped>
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
</style>
