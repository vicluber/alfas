<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
        
        <!-- Dashboard Header -->
        <div class="dashboard-header">
          <div class="dashboard-header-content">
            <div class="dashboard-header-icon">
              <i class="pi pi-shop"></i>
            </div>
            <h1 class="dashboard-title">Mi Negocio</h1>
            <p class="dashboard-subtitle">Gestiona tus productos y descuentos</p>
          </div>
        </div>

        <!-- Dashboard Body -->
        <div class="dashboard-body">
          
          <!-- Discount Status Card -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-chart-line"></i>
              <h3>Estado de Descuentos</h3>
            </div>
            <div class="modern-card-body">
              <Message :severity="messageSeverity" class="discount-message">
                {{ discountMessage }} - ${{ totalDiscount.toFixed(2) }}
              </Message>
            </div>
          </div>

          <!-- Actions Card -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-plus-circle"></i>
              <h3>Acciones</h3>
            </div>
            <div class="modern-card-body">
              <router-link to="/business/create-product" custom v-slot="{ navigate }">
                <Button 
                  label="Crear Producto" 
                  @click="navigate" 
                  icon="pi pi-plus"
                  class="action-btn"
                >
                  <i class="pi pi-plus"></i>
                  <span>Crear Producto</span>
                </Button>
              </router-link>
            </div>
          </div>

          <!-- Credit Management Section -->
          <CreditManagement />

    <!-- Search and Filter -->
    <!--<div class="row mb-4">
      <div class="col-md-6 mb-2 mb-md-0">
        <span class="p-input-icon-left w-100">
          <i class="pi pi-search" />
          <InputText placeholder="Buscar productos" class="w-100" />
        </span>
      </div>
      <div class="col-md-6">
        <div class="d-flex gap-2">
          <Dropdown
            placeholder="Estado"
            :options="['Todos', 'Activo', 'Sin stock', 'En oferta']"
            class="flex-grow-1"
          />
          <Dropdown
            placeholder="Ordenar por"
            :options="['Más nuevo', 'Precio: menor a mayor', 'Precio: mayor a menor', 'Más vendido']"
            class="flex-grow-1"
          />
        </div>
      </div>
    </div>-->

          <!-- Products Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-box"></i>
              <h3>Mis Productos</h3>
            </div>
            <div class="modern-card-body">
              <div class="content-grid">
                <div class="grid-item" v-for="product in products" :key="product.id">
                  <Card class="product-card">
                    <template #header>
                      <img :src="`/storage/${product.file.file_path}`" :alt="product.name" class="product-image" />
                    </template>
                  
                  <template #title>
                    <div class="d-flex justify-content-between align-items-center">
                      <h5 class="mb-0">{{ product.name }}</h5>
                      <div class="d-flex flex-column align-items-end">
                        <span class="original-price">${{ Number(product.price).toFixed(2) }}</span>
                        <span class="discounted-price">
                          ${{ (product.price - product.price * product.discount / 100).toFixed(2) }}
                        </span>
                      </div>
                    </div>
                  </template>
                  
                  <template #content>
                    <p class="mb-2">{{ product.description }}</p>
                    <div v-if="product.categories && product.categories.length > 0" class="product-categories mb-2">
                      <div class="category-tags">
                        <span 
                          v-for="category in product.categories" 
                          :key="category.id" 
                          class="category-tag"
                        >
                          {{ category.name }}
                        </span>
                      </div>
                    </div>
                    <small class="text-muted">Added: {{ product.created_at }}</small>
                  </template>
                  
                  <template #footer>
                    <div class="d-flex justify-content-between">
                      <Button icon="pi pi-pencil" class="p-button-text p-button-sm" :onClick="() => handleEdit(product.id)" />
                      <Button icon="pi pi-trash" class="p-button-text p-button-danger p-button-sm" :onClick="() => handleDelete(product.id)" />
                    </div>
                    </template>
                  </Card>
                </div>
              </div>
            </div>
          </div>
          
        </div>
      </div>
  </div>
</template>
  
<script setup>
import { Button, Card, Message } from 'primevue';
import { onMounted, computed } from 'vue';
import { useProductStore } from '@/js/stores/product';
import { useUserStore } from '@/js/stores/user';
import { usePeopleStore } from '@/js/stores/people';
import { useBusinessStore } from '@/js/stores/business';
import { useRouter, useRoute } from 'vue-router';
import { storeToRefs } from 'pinia';
import CreditManagement from '@/js/components/common/CreditManagement.vue';

const productStore = useProductStore();
const userStore = useUserStore();
const peopleStore = usePeopleStore();
const businessStore = useBusinessStore();

const { businessName, businessAddress, businessCityName, businessMinimumDiscountThreshold } = storeToRefs(businessStore);

const products = computed(() => productStore.products);
const router = useRouter();

const totalDiscount = computed(() => {
  if (!Array.isArray(products.value)) return 0;
  return products.value.reduce((sum, product) => {
    const price = Number(product.price) || 0;
    const discountPercent = Number(product.discount) || 0;
    return sum + price * discountPercent / 100;
  }, 0);
});

const discountMessage = computed(() => {
  const threshold = businessMinimumDiscountThreshold.value;
  return totalDiscount.value >= threshold
    ? 'Ya estás cumpliendo con el minimo solicitado'
    : `Sus ofertas no serán publicadas hasta que el total en descuentos sea de $${threshold.toLocaleString()}`;
});

const messageSeverity = computed(() =>
  totalDiscount.value >= businessMinimumDiscountThreshold.value ? 'success' : 'warn'
);


onMounted(() => {
  if (peopleStore.businessId) {
    productStore.loadProductsForBusiness(peopleStore.businessId);
  }
});

const handleDelete = (productId) => {
  console.log('Deleting product with ID:', productId);
  productStore.deleteProduct(productId);
}

const handleEdit = (productId) => {
  console.log('Redirect to edit product with ID:', productId);
  router.push({ name: 'edit-product-business', params: { id: productId } });
}

</script>

<style lang="scss" scoped>
// Component-specific styles only
.discount-message {
  width: 100%;
  border-radius: 12px;
  font-weight: 600;
}

// Product-specific styles (not general purpose)
.product-card {
  height: 100%;
  transition: transform 0.3s ease, box-shadow 0.3s ease;
  border-radius: 16px;
  overflow: hidden;
  
  &:hover {
    transform: translateY(-5px);
    box-shadow: 0 10px 25px rgba(50, 145, 161, 0.2);
  }
}

.product-image {
  width: 100%;
  height: 180px;
  object-fit: cover;
}

.product-categories {
  margin-bottom: 0.5rem;
}

.category-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 0.25rem;
}

.category-tag {
  display: inline-block;
  background: #f8f9fa;
  color: #6c757d;
  font-size: 0.7rem;
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  border: 1px solid #e9ecef;
  font-weight: 500;
}

.original-price {
  font-size: 0.9rem;
  text-decoration: line-through;
  color: #6c757d;
}

.discounted-price {
  font-weight: bold;
  font-size: 1.2rem;
  color: #3291a1;
}
</style>
