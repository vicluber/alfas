<template>
  <div class="market-products-container">

    <!-- Pending marketplace purchase voucher -->
    <MarketplacePurchaseVoucher
      v-if="pendingPurchases.length > 0"
      :purchases="pendingPurchases"
      class="voucher-section"
      @use="onUsePurchase"
    />

    <!-- Category Filter -->
    <div class="filters-section" ref="filtersSection">
      <div class="filter-container">
        <div class="filter-group">
          <label class="filter-label">Filtrar por categoría:</label>
          <Select
            v-model="selectedCategory"
            :options="categoryOptions"
            optionLabel="label"
            optionValue="value"
            optionGroupLabel="label"
            optionGroupChildren="items"
            placeholder="Todas las categorías"
            showClear
            class="category-filter"
            @change="filterProducts"
          />
        </div>
        <div class="filter-info">
          {{ filteredProducts.length }} {{ filteredProducts.length === 1 ? 'producto' : 'productos' }} 
          {{ selectedCategory ? 'en esta categoría' : 'disponibles' }}
        </div>
      </div>
    </div>

    <div v-if="isLoading" class="loading-state">
      <div class="spinner-container">
        <i class="pi pi-spin pi-spinner" style="font-size: 2rem; color: #3291a1;"></i>
        <p>Cargando productos del rincón de descuentos...</p>
      </div>
    </div>
    
    <div v-else-if="filteredProducts.length === 0 && marketProducts.length === 0" class="empty-state">
      <div class="empty-icon">
        <i class="pi pi-shopping-bag"></i>
      </div>
      <h3>No hay productos disponibles</h3>
      <p>Actualmente no hay productos en el rincón de descuentos. ¡Vuelve pronto para ver nuevas ofertas!</p>
    </div>

    <div v-else-if="filteredProducts.length === 0 && selectedCategory" class="empty-state">
      <div class="empty-icon">
        <i class="pi pi-filter"></i>
      </div>
      <h3>No hay productos en esta categoría</h3>
      <p>No se encontraron productos para la categoría seleccionada.</p>
    </div>
    
    <div v-else class="products-grid">
      <div class="row g-4">
        <div class="col-lg-4 col-md-6" v-for="mp in filteredProducts" :key="mp.id">
          <div class="product-wrapper">
            <MarketplaceProductItem :marketProduct="mp" />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { Select } from 'primevue';
import { useToast } from 'primevue/usetoast';
import MarketplaceProductItem from './MarketplaceProductItem.vue';
import MarketplacePurchaseVoucher from '@/js/components/dashboards/client-components/MarketplacePurchaseVoucher.vue';
import api from '@/js/services/api';
import { useCategoriesStore } from '@/js/stores/categories';

const categoriesStore = useCategoriesStore();
const toast = useToast();
const marketProducts = ref([]);
const isLoading = ref(false);
const selectedCategory = ref(null);
const filtersSection = ref(null);
const pendingPurchases = ref([]);

const fetchPendingPurchases = async () => {
  try {
    const response = await api.getMyMarketplacePurchases();
    const all = response.data?.data ?? response.data;
    pendingPurchases.value = all.filter(p => !p.expires_at || new Date(p.expires_at) > new Date());
  } catch {
    pendingPurchases.value = [];
  }
};

const onUsePurchase = async (purchase) => {
  try {
    await api.markPurchaseAsUsed(purchase.product.id);
    toast.add({
      severity: 'success',
      summary: 'Producto usado',
      detail: `Código ${purchase.reference_code} presentado correctamente.`,
      life: 4000,
    });
    await fetchPendingPurchases();
  } catch (err) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: err.response?.data?.message || 'No se pudo marcar el producto como usado.',
      life: 3000,
    });
  }
};

// Computed property for category options (grouped by alfa_module)
const categoryOptions = computed(() => {
  return categoriesStore.categoriesGroupedByModule;
});

// Computed property for filtered products
const filteredProducts = computed(() => {
  if (!selectedCategory.value) {
    return marketProducts.value;
  }
  
  return marketProducts.value.filter(mp => {
    const product = mp.product;
    if (!product.categories || product.categories.length === 0) {
      return false;
    }
    return product.categories.some(category => category.id === selectedCategory.value);
  });
});

const filterProducts = () => {
  // Filtering is handled by computed property, this method can be used for additional logic if needed
  console.log('Filter changed to:', selectedCategory.value);
};

onMounted(async () => {
  // Load categories first
  if (!categoriesStore.isLoaded) {
    await categoriesStore.loadActiveCategories();
  }

  // Load market products and pending purchases in parallel
  isLoading.value = true;
  try {
    const [res] = await Promise.all([
      api.getMarketProducts(),
      fetchPendingPurchases(),
    ]);
    marketProducts.value = res.data.data || res.data;
  } catch (err) {
    console.error('Failed to load market products', err);
    marketProducts.value = [];
  } finally {
    isLoading.value = false;
  }
});

// Expose the filtersSection ref so parent component can scroll to it
defineExpose({
  filtersSection
});
</script>

<style scoped>
.market-products-container {
  padding: 2rem 0;
}

.voucher-section {
  margin-bottom: 3rem;
}

/* Filter Section */
.filters-section {
  background: white;
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  margin-bottom: 2rem;
  padding: 1.5rem;
}

.filter-container {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 1rem;
}

.filter-group {
  display: flex;
  align-items: center;
  gap: 1rem;
}

.filter-label {
  font-weight: 600;
  color: #2c3e50;
  font-size: 0.95rem;
  margin: 0;
}

.category-filter {
  min-width: 200px;
}

.filter-info {
  color: #6c757d;
  font-size: 0.9rem;
  font-weight: 500;
}

@media (max-width: 768px) {
  .filter-container {
    flex-direction: column;
    align-items: stretch;
    gap: 1rem;
  }
  
  .filter-group {
    flex-direction: column;
    align-items: stretch;
    gap: 0.5rem;
  }
  
  .category-filter {
    min-width: unset;
    width: 100%;
  }
  
  .filter-info {
    text-align: center;
  }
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
