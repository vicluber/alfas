<template>
  <div class="component-main">
    <!-- Business Info Header -->
    <div class="row mb-4" v-if="businessName">
      <div class="col-12">
        <div class="business-header">
          <h2 class="business-title">{{ businessName }}</h2>
          <p class="business-info" v-if="businessAddress">{{ businessAddress }} - {{ businessCityName }}</p>
        </div>
      </div>
    </div>

    <!-- Discount Info Row -->
    <div class="row mb-4">
      <div class="col-12">
        <Message :severity="messageSeverity" class="w-100">
          {{ discountMessage }} - ${{ totalDiscount.toFixed(2) }}
        </Message>
      </div>
    </div>

    <!-- Actions Row -->
    <div class="row mb-4">
      <div class="col-12">
        <div class="text-center">
          <router-link to="/business/create-product" custom v-slot="{ navigate }">
            <Button label="Crear Producto" severity="secondary" @click="navigate" icon="pi pi-plus"
              class="p-button-primary" />
          </router-link>
        </div>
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

    <!-- Products Grid -->
    <div class="row">
      <!-- Product Card -->
      <div class="col-md-6 col-lg-4 mb-4" v-for="product in products" :key="product.id">
        <Card class="product-card h-100">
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
              <!-- <Button icon="pi pi-eye" class="p-button-text p-button-sm" /> -->
              <Button icon="pi pi-trash" class="p-button-text p-button-danger p-button-sm" :onClick="() => handleDelete(product.id)" />
              <!-- <Button label="Quick Sale" icon="pi pi-shopping-cart" class="p-button-sm" /> -->
            </div>
          </template>
        </Card>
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
.business-header {
  text-align: center;
  padding: 1.5rem 0;
  border-bottom: 2px solid #f1f3f4;
  margin-bottom: 1rem;
}

.business-title {
  color: #2c3e50;
  font-weight: 700;
  font-size: 1.8rem;
  margin: 0 0 0.5rem 0;
}

.business-info {
  color: #6c757d;
  font-size: 1rem;
  margin: 0;
  font-weight: 500;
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
  color: #30455B;
}

.product-card {
  position: relative;
  transition: transform 0.2s, box-shadow 0.2s;
}

.product-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 5px 15px rgba(0,0,0,0.1);
}

</style>
