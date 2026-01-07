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

          <!-- MercadoPago Connection Section - Only show if NOT connected -->
          <ConnectMercadoPago v-if="!mercadoPagoConnected" class="mb-4" />

          <!-- Main Dashboard Content - Only show if connected -->
          <div v-if="mercadoPagoConnected">

          <!-- Discount Status Card -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-chart-line"></i>
              <h3>Estado de Descuentos</h3>
            </div>
            <div class="modern-card-body">
              <div v-if="totalDiscount < businessMinimumDiscountThreshold" class="discount-comparison">
                <div class="discount-value">
                  <span class="label">Tus Descuentos Totales</span>
                  <span class="amount">
                    ${{ totalDiscount.toLocaleString('es-AR', { minimumFractionDigits: 2, maximumFractionDigits: 2 }) }}
                  </span>
                </div>
                <div class="discount-separator">
                  <i class="pi pi-arrow-right"></i>
                </div>
                <div class="discount-threshold">
                  <span class="label">Mínimo Requerido</span>
                  <span class="amount threshold">
                    ${{ businessMinimumDiscountThreshold.toLocaleString('es-AR', { minimumFractionDigits: 2, maximumFractionDigits: 2 }) }}
                  </span>
                </div>
              </div>
              <Message :severity="messageSeverity" class="discount-message" :class="{ 'mt-3': totalDiscount < businessMinimumDiscountThreshold }">
                {{ discountMessage }}
              </Message>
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

                <!-- Create Product Card -->
                <router-link to="/business/create-product" class="grid-item create-product-link">
                  <Card class="product-card create-product-card">
                    <template #content>
                      <div class="create-product-content">
                        <i class="pi pi-plus-circle"></i>
                        <h5>Crear Producto</h5>
                        <p>Agrega un nuevo producto a tu catálogo</p>
                      </div>
                    </template>
                  </Card>
                </router-link>
              </div>
            </div>
          </div>

          </div><!-- End Main Dashboard Content -->

        </div>
      </div>
  </div>
</template>
  
<script setup>
import { Button, Card, Message } from 'primevue';
import { onMounted, computed, ref } from 'vue';
import { useProductStore } from '@/js/stores/product';
import { useUserStore } from '@/js/stores/user';
import { usePeopleStore } from '@/js/stores/people';
import { useBusinessStore } from '@/js/stores/business';
import { useRouter, useRoute } from 'vue-router';
import { storeToRefs } from 'pinia';
import CreditManagement from '@/js/components/common/CreditManagement.vue';
import ConnectMercadoPago from '@/js/components/dashboards/business-components/ConnectMercadoPago.vue';
import api from '@/js/services/api';

const productStore = useProductStore();
const userStore = useUserStore();
const peopleStore = usePeopleStore();
const businessStore = useBusinessStore();

const { businessName, businessAddress, businessCityName, businessMinimumDiscountThreshold } = storeToRefs(businessStore);

const products = computed(() => productStore.products);
const router = useRouter();
const mercadoPagoConnected = ref(false);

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
    ? '¡Excelente! Ya estás cumpliendo con el mínimo solicitado. Tus productos están disponibles para los clientes.'
    : 'Tus ofertas no serán publicadas hasta que alcances el mínimo de descuentos requerido.';
});

const messageSeverity = computed(() =>
  totalDiscount.value >= businessMinimumDiscountThreshold.value ? 'success' : 'warn'
);


onMounted(async () => {
  if (peopleStore.businessId) {
    productStore.loadProductsForBusiness(peopleStore.businessId);
  }

  // Load MercadoPago connection status
  try {
    const { data } = await api.getMercadoPagoStatus();
    mercadoPagoConnected.value = data.connected;
  } catch (error) {
    console.error('Error loading MercadoPago status:', error);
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
.discount-comparison {
  display: flex;
  align-items: center;
  justify-content: space-around;
  gap: 2rem;
  padding: 1.5rem;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  border-radius: 12px;

  @media (max-width: 768px) {
    flex-direction: column;
    gap: 1.5rem;
  }
}

.discount-value,
.discount-threshold {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.5rem;

  .label {
    font-size: 0.875rem;
    font-weight: 600;
    color: #6c757d;
    text-transform: uppercase;
    letter-spacing: 0.5px;
  }

  .amount {
    font-size: 2.5rem;
    font-weight: 700;
    color: #dc3545;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;

    &.success {
      color: #28a745;
    }

    &.threshold {
      color: #3291a1;
    }
  }
}

.discount-separator {
  font-size: 2rem;
  color: #6c757d;

  @media (max-width: 768px) {
    transform: rotate(90deg);
  }
}

.discount-message {
  width: 100%;
  border-radius: 12px;
  font-weight: 600;
}

// Product-specific styles (not general purpose)
.create-product-link {
  text-decoration: none;
  color: inherit;
}

.create-product-card {
  border: 2px dashed #3291a1;
  background: linear-gradient(135deg, #f0f9fa 0%, #e6f4f6 100%);
  cursor: pointer;
  transition: all 0.3s ease;

  &:hover {
    transform: translateY(-8px);
    border-color: #2c7d8c;
    box-shadow: 0 8px 24px rgba(50, 145, 161, 0.2);
  }

  .create-product-content {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 3rem 1.5rem;
    text-align: center;
    min-height: 300px;

    i {
      font-size: 4rem;
      color: #3291a1;
      margin-bottom: 1rem;
    }

    h5 {
      color: #2c3e50;
      font-weight: 700;
      margin-bottom: 0.5rem;
    }

    p {
      color: #6c757d;
      font-size: 0.9rem;
      margin: 0;
    }
  }
}

.product-card {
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
