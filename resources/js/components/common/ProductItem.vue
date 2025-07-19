<template>
  <Card class="product-card h-100">
    <template #header>
      <img v-if="product.file" :src="`/storage/${product.file.file_path}`" :alt="product.name" class="product-image" />
    </template>
    <template #title>
      <div class="d-flex justify-content-between align-items-center">
        <h5 class="mb-0">{{ product.name }}</h5>
        <span class="product-price">${{ Number(product.price).toFixed(2) }}</span>
      </div>
    </template>
    <template #content>
      <p class="mb-2">{{ product.description }}</p>
    </template>
  </Card>
</template>

<script setup>
import { Card } from 'primevue';

const props = defineProps({
  product: {
    type: Object,
    required: true,
  },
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
