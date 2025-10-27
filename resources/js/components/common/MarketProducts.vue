<template>
  <div class="market-products-container">
    <div v-if="isLoading" class="loading-state">
      <div class="spinner-container">
        <i class="pi pi-spin pi-spinner" style="font-size: 2rem; color: #3291a1;"></i>
        <p>Cargando productos del marketplace...</p>
      </div>
    </div>
    
    <div v-else-if="marketProducts.length === 0" class="empty-state">
      <div class="empty-icon">
        <i class="pi pi-shopping-bag"></i>
      </div>
      <h3>No hay productos disponibles</h3>
      <p>Actualmente no hay productos en el marketplace global. ¡Vuelve pronto para ver nuevas ofertas!</p>
    </div>
    
    <div v-else class="products-grid">
      <div class="row g-4">
        <div class="col-lg-4 col-md-6" v-for="mp in marketProducts" :key="mp.id">
          <div class="product-wrapper">
            <ProductItem :product="mp.product" />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import ProductItem from './ProductItem.vue';
import api from '@/js/services/api';

const marketProducts = ref([]);
const isLoading = ref(false);

onMounted(async () => {
  isLoading.value = true;
  try {
    const res = await api.getMarketProducts();
    marketProducts.value = res.data.data || res.data;
  } catch (err) {
    console.error('Failed to load market products', err);
    marketProducts.value = [];
  } finally {
    isLoading.value = false;
  }
});
</script>

<style scoped>
.market-products-container {
  padding: 2rem 0;
}

/* Loading State */
.loading-state {
  text-align: center;
  padding: 4rem 2rem;
}

.spinner-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
}

.spinner-container p {
  color: #6c757d;
  font-size: 1.1rem;
  margin: 0;
}

/* Empty State */
.empty-state {
  text-align: center;
  padding: 4rem 2rem;
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
}

.empty-icon {
  margin-bottom: 1.5rem;
}

.empty-icon i {
  font-size: 4rem;
  color: #dee2e6;
}

.empty-state h3 {
  color: #2c3e50;
  font-size: 1.5rem;
  font-weight: 700;
  margin-bottom: 1rem;
}

.empty-state p {
  color: #6c757d;
  font-size: 1rem;
  line-height: 1.6;
  max-width: 400px;
  margin: 0 auto;
}

/* Products Grid */
.products-grid {
  animation: fadeInUp 0.6s ease-out;
}

.product-wrapper {
  height: 100%;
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

/* Mobile Responsive */
@media (max-width: 768px) {
  .market-products-container {
    padding: 1rem 0;
  }
  
  .loading-state, .empty-state {
    padding: 2rem 1rem;
  }
  
  .empty-icon i {
    font-size: 3rem;
  }
  
  .empty-state h3 {
    font-size: 1.3rem;
  }
  
  .spinner-container p {
    font-size: 1rem;
  }
}
</style>
