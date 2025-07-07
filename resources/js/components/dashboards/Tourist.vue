<template>
  <div class="col-12 mb-3 text-center d-flex flex-row">
        <div class="w-50 bg-primary text-white h3">Plan</div>
        <div class="w-50 bg-secondary text-white h3">Global</div>
      </div>
  <div class="p-3 component-main">
    <div class="row">
      
      <div class="col-md-6 col-lg-4 mb-4" v-for="product in products" :key="product.id">
        <Card class="product-card h-100">
          <template #header>
            <img :src="`/storage/${product.file.file_path}`" :alt="product.name" class="product-image" />
          </template>

          <template #title>
            <div class="d-flex justify-content-between align-items-center">
              <h5 class="mb-0">{{ product.name }}</h5>
              <span class="product-price">${{ Number(product.price).toFixed(2) }}</span>
            </div>
          </template>

          <template #content>
            <p class="mb-2">{{ product.description }}</p>
            <small class="text-muted">Added: {{ product.created_at }}</small>
          </template>
        </Card>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Card } from 'primevue';
import { onMounted, computed } from 'vue';
import { useProductStore } from '@/js/stores/product';
import api from '@/js/services/api';

const productStore = useProductStore();
const products = computed(() => productStore.products);

const loadProducts = async () => {
  try {
    const response = await api.getTouristProducts();
    productStore.setProducts(response.data);
  } catch (err) {
    console.error('Failed to load products for tourist', err);
  }
};

onMounted(() => {
  loadProducts();
});
</script>

<style scoped>
.product-image {
  width: 100%;
  height: 180px;
  object-fit: cover;
}

.product-price {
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
