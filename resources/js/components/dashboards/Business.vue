<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
        
        <!-- Dashboard Header -->
        <div class="dashboard-header">
          <div class="dashboard-header-content">
            <div class="row align-items-center">
              <div class="col-8">
                <h1 class="dashboard-title">{{ businessName || 'Mi Negocio' }}</h1>
                <p class="dashboard-subtitle">Gestiona tus productos y descuentos</p>
              </div>
              <div class="col-4 text-end">
                <div class="dashboard-header-logo">
                  <img v-if="businessLogoUrl" :src="businessLogoUrl" :alt="businessName" class="business-logo-icon" />
                  <i v-else class="pi pi-shop"></i>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Dashboard Body -->
        <div class="dashboard-body">

          <!-- MercadoPago Connection Section - Only show if NOT connected -->
          <ConnectMercadoPago v-if="!mercadoPagoConnected" class="mb-4" />

          <!-- Main Dashboard Content - Only show if connected -->
          <div v-if="mercadoPagoConnected">

          <!-- Status Checklist Card -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-check-circle"></i>
              <h3>Estado</h3>
            </div>
            <div class="modern-card-body">
              <div class="status-checklist">
                <!-- MercadoPago Connection -->
                <div class="status-item" :class="{ 'status-success': mercadoPagoConnected, 'status-error': !mercadoPagoConnected }">
                  <i :class="mercadoPagoConnected ? 'pi pi-check-circle' : 'pi pi-times-circle'"></i>
                  <div class="status-content">
                    <span class="status-label">MercadoPago Conectado</span>
                    <span class="status-detail">{{ mercadoPagoConnected ? 'Cuenta vinculada correctamente' : 'Debes conectar tu cuenta' }}</span>
                  </div>
                </div>

                <!-- Minimum Discount -->
                <div class="status-item" :class="{ 'status-success': meetsMinimumDiscount, 'status-error': !meetsMinimumDiscount }">
                  <i :class="meetsMinimumDiscount ? 'pi pi-check-circle' : 'pi pi-times-circle'"></i>
                  <div class="status-content">
                    <span class="status-label">Descuento Mínimo</span>
                    <span class="status-detail">
                      ${{ totalDiscount.toLocaleString('es-AR', { minimumFractionDigits: 2, maximumFractionDigits: 2 }) }}
                      de ${{ businessMinimumDiscountThreshold.toLocaleString('es-AR', { minimumFractionDigits: 2, maximumFractionDigits: 2 }) }} requeridos
                    </span>
                  </div>
                </div>

                <!-- Product Count -->
                <div class="status-item" :class="{ 'status-success': meetsProductCount, 'status-error': !meetsProductCount }">
                  <i :class="meetsProductCount ? 'pi pi-check-circle' : 'pi pi-times-circle'"></i>
                  <div class="status-content">
                    <span class="status-label">Cantidad de Productos</span>
                    <span class="status-detail">{{ productCount }} producto{{ productCount !== 1 ? 's' : '' }} (requiere 7-15)</span>
                  </div>
                </div>
              </div>

              <!-- Overall Status Message -->
              <Message :severity="overallStatusSeverity" class="mt-3">
                {{ overallStatusMessage }}
              </Message>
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
                      <img :src="product.file.full_url" :alt="product.name" class="product-image" />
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
                      <Button icon="pi pi-trash" class="p-button-text p-button-danger p-button-sm" :onClick="() => handleDelete(product)" />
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
import { useConfirm } from 'primevue/useconfirm';
import { onMounted, computed, ref } from 'vue';
import { useProductStore } from '@/js/stores/product';
import { useUserStore } from '@/js/stores/user';
import { usePeopleStore } from '@/js/stores/people';
import { useBusinessStore } from '@/js/stores/business';
import { useRouter, useRoute } from 'vue-router';
import { storeToRefs } from 'pinia';
import ConnectMercadoPago from '@/js/components/dashboards/business-components/ConnectMercadoPago.vue';
import api from '@/js/services/api';

const productStore = useProductStore();
const userStore = useUserStore();
const peopleStore = usePeopleStore();
const businessStore = useBusinessStore();

const { businessName, businessAddress, businessCityName, businessMinimumDiscountThreshold, businessLogoUrl } = storeToRefs(businessStore);

const products = computed(() => productStore.products);
const router = useRouter();
const mercadoPagoConnected = ref(false);
const confirm = useConfirm();

const totalDiscount = computed(() => {
  if (!Array.isArray(products.value)) return 0;
  return products.value.reduce((sum, product) => {
    const price = Number(product.price) || 0;
    const discountPercent = Number(product.discount) || 0;
    return sum + price * discountPercent / 100;
  }, 0);
});

const productCount = computed(() => {
  if (!Array.isArray(products.value)) return 0;
  return products.value.length;
});

const meetsMinimumDiscount = computed(() => {
  return totalDiscount.value >= businessMinimumDiscountThreshold.value;
});

const meetsProductCount = computed(() => {
  const count = productCount.value;
  return count >= 7 && count <= 15;
});

const allRequirementsMet = computed(() => {
  return mercadoPagoConnected.value && meetsMinimumDiscount.value && meetsProductCount.value;
});

const overallStatusMessage = computed(() => {
  if (allRequirementsMet.value) {
    return '✅ ¡Perfecto! Tu negocio cumple con todos los requisitos y está visible para los clientes.';
  }

  const pending = [];
  if (!mercadoPagoConnected.value) pending.push('conectar MercadoPago');
  if (!meetsMinimumDiscount.value) pending.push('alcanzar el descuento mínimo');
  if (!meetsProductCount.value) pending.push('ajustar la cantidad de productos');

  return `⚠️ Tu negocio no será visible hasta que: ${pending.join(', ')}.`;
});

const overallStatusSeverity = computed(() => {
  return allRequirementsMet.value ? 'success' : 'warn';
});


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

const handleDelete = (product) => {
  confirm.require({
    message: `¿Estás seguro de que deseas eliminar "${product.name}"?`,
    header: 'Confirmar Eliminación',
    icon: 'pi pi-exclamation-triangle',
    rejectLabel: 'Cancelar',
    acceptLabel: 'Eliminar',
    rejectClass: 'p-button-secondary p-button-outlined',
    acceptClass: 'p-button-danger',
    accept: () => {
      productStore.deleteProduct(product.id);
    }
  });
}

const handleEdit = (productId) => {
  console.log('Redirect to edit product with ID:', productId);
  router.push({ name: 'edit-product-business', params: { id: productId } });
}

</script>

<style lang="scss" scoped>
// Component-specific styles only

// Dashboard Header Logo Container
.dashboard-header-logo {
  display: flex;
  align-items: center;
  justify-content: flex-end;

  i {
    font-size: 5rem;
    color: rgba(255, 255, 255, 0.9);
  }
}

// Business Logo Icon
.business-logo-icon {
  width: 120px;
  height: 120px;
  border-radius: 50%;
  object-fit: cover;
  border: 3px solid rgba(255, 255, 255, 0.3);
  box-shadow: 0 6px 20px rgba(0, 0, 0, 0.2);
  background: white;
}

// Adjust title and subtitle alignment
.dashboard-title {
  text-align: left;
  margin-bottom: 0.5rem;
}

.dashboard-subtitle {
  text-align: left;
  margin: 0;
}

// Status Checklist Styles
.status-checklist {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.status-item {
  display: flex;
  align-items: flex-start;
  gap: 1rem;
  padding: 1rem;
  border-radius: 8px;
  background: #f8f9fa;
  transition: all 0.3s ease;

  i {
    font-size: 1.5rem;
    margin-top: 0.1rem;
    flex-shrink: 0;
  }

  &.status-success {
    background: linear-gradient(135deg, #d4edda 0%, #c3e6cb 100%);
    border-left: 4px solid #28a745;

    i {
      color: #28a745;
    }
  }

  &.status-error {
    background: linear-gradient(135deg, #f8d7da 0%, #f5c6cb 100%);
    border-left: 4px solid #dc3545;

    i {
      color: #dc3545;
    }
  }
}

.status-content {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  flex: 1;

  .status-label {
    font-weight: 700;
    font-size: 1rem;
    color: #2c3e50;
  }

  .status-detail {
    font-size: 0.875rem;
    color: #6c757d;
    font-weight: 500;
  }
}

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
