<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Dashboard Header -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-shop"></i>
          </div>
          <h1 class="dashboard-title">{{ businessName || 'Productos' }}</h1>
          <p class="dashboard-subtitle">Descubre productos con descuentos exclusivos</p>
        </div>
      </div>

      <!-- Dashboard Body -->
      <div class="dashboard-body">
        
        <!-- Products Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-box"></i>
            <h3>Productos Disponibles</h3>
            <div class="product-count">
              {{ products.length }} {{ products.length === 1 ? 'descuento' : 'descuentos' }}
            </div>
          </div>
          <div class="modern-card-body">
            <div v-if="products.length > 0" class="content-grid">
              <div class="grid-item" v-for="product in products" :key="product.id">
                <ProductItem 
                  :product="product" 
                  :showSellButton="canSellProducts" 
                  @product-sold="handleProductSold"
                />
              </div>
            </div>
            <div v-else class="empty-state">
              <div class="empty-icon">
                <i class="pi pi-inbox"></i>
              </div>
              <h3 class="empty-title">No hay productos disponibles</h3>
              <p class="empty-description">Este negocio aún no ha publicado productos con descuentos.</p>
            </div>
          </div>
        </div>
        
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { ref, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { useUserStore } from '@/js/stores/user';
import { storeToRefs } from 'pinia';
import ProductItem from './ProductItem.vue';
import api from '@/js/services/api';

const route = useRoute();
const router = useRouter();
const userStore = useUserStore();
const { email } = storeToRefs(userStore);

const businessId = Number(route.params.id);
const products = ref([]);
const businessName = ref('');
const canSellProducts = ref(false);

onMounted(async () => {
  try {
    // Load products
    const res = await api.getClientProductsByBusiness(businessId);
    products.value = res.data.data;
    
    // Get business name from first product if available
    if (products.value.length > 0 && products.value[0].business) {
      businessName.value = products.value[0].business.name;
    }

    // Check plan status to determine if user can sell products
    if (email.value) {
      const planRes = await api.checkPlanStatus(email.value);
      const plan = planRes.data.plan;

      // Users can sell products only if:
      // 1. They purchased their plan (not received via invitation/agency)
      // 2. Their plan is for "Turismo" module (alfa_module_id = 5)
      // NOTE: Turismo module ID is hardcoded as 5 - this is intentional and should remain fixed
      // FEATURE DISABLED - Manual marketplace selling temporarily disabled
      canSellProducts.value = false;
      // Original logic (disabled):
      // canSellProducts.value =
      //   planRes.data.acquisition_method === 'purchase' &&
      //   plan?.alfa_module_id === 5;
    }
  } catch (err) {
    console.error('Failed to load products or plan status', err);
  }
});

const goBack = () => {
  router.back();
};

const handleProductSold = (productId) => {
  // Remove the sold product from the products array
  products.value = products.value.filter(product => product.id !== productId);
};
</script>

<style scoped>
/* Navigation Section */
.navigation-section {
  margin: 2rem 0;
  display: flex;
  justify-content: flex-start;
}

.back-button {
  background: rgba(255, 255, 255, 0.9);
  color: #3291a1;
  border: 1px solid rgba(50, 145, 161, 0.2);
  padding: 0.75rem 1.5rem;
  border-radius: 12px;
  font-weight: 600;
  transition: all 0.3s ease;
  backdrop-filter: blur(10px);
  
  &:hover {
    background: white;
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(50, 145, 161, 0.2);
    border-color: #3291a1;
  }
}

/* Product Count Badge */
.product-count {
  background: rgba(255, 255, 255, 0.2);
  color: white;
  padding: 0.25rem 0.75rem;
  border-radius: 12px;
  font-size: 0.8rem;
  font-weight: 600;
  margin-left: auto;
}

/* Empty State */
.empty-state {
  text-align: center;
  padding: 4rem 2rem;
  color: #6c757d;
}

.empty-icon {
  margin-bottom: 2rem;
  
  i {
    font-size: 4rem;
    color: #dee2e6;
  }
}

.empty-title {
  font-size: 1.5rem;
  font-weight: 600;
  color: #495057;
  margin-bottom: 1rem;
}

.empty-description {
  font-size: 1rem;
  line-height: 1.6;
  max-width: 400px;
  margin: 0 auto;
}

/* Responsive Design */
@media (max-width: 768px) {
  .navigation-section {
    margin: 1rem 0;
  }
  
  .empty-state {
    padding: 2rem 1rem;
  }
  
  .empty-icon i {
    font-size: 3rem;
  }
  
  .empty-title {
    font-size: 1.3rem;
  }
}
</style>
