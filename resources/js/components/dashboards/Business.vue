<template>
  <div class="business-dashboard">
    <div class="dashboard-background">
      <div class="dashboard-content">
        
        <!-- Dashboard Header -->
        <div class="dashboard-header">
          <div class="header-content">
            <div class="header-icon">
              <i class="pi pi-shop"></i>
            </div>
            <h1 class="dashboard-title">Mi Negocio</h1>
            <p class="dashboard-subtitle">Gestiona tus productos y descuentos</p>
          </div>
        </div>

        <!-- Dashboard Body -->
        <div class="dashboard-body">
          
          <!-- Discount Status Card -->
          <div class="status-card">
            <div class="card-header">
              <i class="pi pi-chart-line"></i>
              <h3>Estado de Descuentos</h3>
            </div>
            <div class="card-body">
              <Message :severity="messageSeverity" class="discount-message">
                {{ discountMessage }} - ${{ totalDiscount.toFixed(2) }}
              </Message>
            </div>
          </div>

          <!-- Actions Card -->
          <div class="actions-card">
            <div class="card-header">
              <i class="pi pi-plus-circle"></i>
              <h3>Acciones</h3>
            </div>
            <div class="card-body">
              <router-link to="/business/create-product" custom v-slot="{ navigate }">
                <Button 
                  label="Crear Producto" 
                  @click="navigate" 
                  icon="pi pi-plus"
                  class="create-product-btn"
                >
                  <i class="pi pi-plus"></i>
                  <span>Crear Producto</span>
                </Button>
              </router-link>
            </div>
          </div>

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
          <div class="products-card">
            <div class="card-header">
              <i class="pi pi-box"></i>
              <h3>Mis Productos</h3>
            </div>
            <div class="card-body products-grid">
              <div class="product-item" v-for="product in products" :key="product.id">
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

const productStore = useProductStore();
const userStore = useUserStore();
const peopleStore = usePeopleStore();
const businessStore = useBusinessStore();

const { businessName, businessAddress, businessCityName } = storeToRefs(businessStore);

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
  return totalDiscount.value >= 20000
    ? 'Ya estás cumpliendo con el minimo solicitado'
    : 'Sus ofertas no serán publicadas hasta que el total en descuentos sea de $20.000';
});

const messageSeverity = computed(() =>
  totalDiscount.value >= 20000 ? 'success' : 'warn'
);


onMounted(() => {
  if (peopleStore.businessId) {
    productStore.loadProductsForBusiness(peopleStore.businessId);
    console.log('Products:', products.value)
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
// Main Dashboard Container
.business-dashboard {
  min-height: 100vh;
  padding: 1.5rem 0;
}

.dashboard-background {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  min-height: 100vh;
  position: relative;
  
  &::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0; bottom: 0;
    background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" width="60" height="60" viewBox="0 0 60 60"><circle cx="30" cy="30" r="2" fill="white"/></svg>') repeat;
    opacity: 0.1;
    pointer-events: none;
  }
}

.dashboard-content {
  position: relative;
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1.5rem;
}

// Header Section
.dashboard-header {
  text-align: center;
  color: white;
  margin-bottom: 3rem;
  padding: 2rem 0;
}

.header-content {
  animation: fadeInUp 0.8s ease-out;
}

.header-icon {
  width: 80px;
  height: 80px;
  margin: 0 auto 1.5rem;
  background: rgba(255, 255, 255, 0.15);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  
  i {
    font-size: 2rem;
    color: white;
  }
}

.dashboard-title {
  font-size: 3rem;
  font-weight: 800;
  margin-bottom: 1rem;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  
  @media (max-width: 768px) {
    font-size: 2.5rem;
  }
}

.dashboard-subtitle {
  font-size: 1.2rem;
  opacity: 0.9;
  margin-bottom: 0;
  font-weight: 400;
  
  @media (max-width: 768px) {
    font-size: 1rem;
  }
}

// Dashboard Body
.dashboard-body {
  animation: slideInUp 0.8s ease-out 0.2s both;
  display: flex;
  flex-direction: column;
  gap: 2rem;
}

// Card Components
.status-card, .actions-card, .products-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.15);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  transition: all 0.4s ease;
  
  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 12px 40px rgba(50, 145, 161, 0.2);
  }
}

.card-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  padding: 1.5rem 2rem;
  display: flex;
  align-items: center;
  gap: 1rem;
  position: relative;
  overflow: hidden;
  
  &::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0; bottom: 0;
    background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="0 0 40 40"><circle cx="20" cy="20" r="1.5" fill="white"/></svg>') repeat;
    opacity: 0.2;
    pointer-events: none;
  }
  
  i {
    font-size: 1.5rem;
    position: relative;
    z-index: 1;
  }
  
  h3 {
    font-size: 1.4rem;
    font-weight: 700;
    margin: 0;
    position: relative;
    z-index: 1;
  }
}

.card-body {
  padding: 2rem;
  
  @media (max-width: 768px) {
    padding: 1.5rem;
  }
}

// Discount Message Styling
.discount-message {
  width: 100%;
  border-radius: 12px;
  font-weight: 600;
}

// Create Product Button
.create-product-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  padding: 1rem 2rem;
  border-radius: 12px;
  font-weight: 600;
  transition: all 0.3s ease;
  box-shadow: 0 6px 20px rgba(50, 145, 161, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  width: 100%;
  max-width: 300px;
  margin: 0 auto;
  
  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 10px 30px rgba(50, 145, 161, 0.4);
    background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
  }
}

// Products Grid
.products-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 1.5rem;
  
  @media (max-width: 768px) {
    grid-template-columns: 1fr;
  }
}

.product-item {
  height: 100%;
}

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

// Animations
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

@keyframes slideInUp {
  from {
    opacity: 0;
    transform: translateY(50px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

// Responsive Design
@media (max-width: 768px) {
  .business-dashboard {
    padding: 1rem 0;
  }
  
  .dashboard-content {
    padding: 0 1rem;
  }
  
  .dashboard-header {
    margin-bottom: 2rem;
    padding: 1.5rem 0;
  }
  
  .dashboard-body {
    gap: 1.5rem;
  }
}
</style>
