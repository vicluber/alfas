<template>
  <div class="p-3 component-main">
    <div class="mb-3">
      <Button label="Volver" icon="pi pi-arrow-left" class="p-button-text" @click="goBack" />
    </div>
    <div class="row">
      <div class="col-md-6 col-lg-4 mb-4" v-for="product in products" :key="product.id">
        <ProductItem :product="product" />
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { ref, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import ProductItem from './ProductItem.vue';
import api from '@/js/services/api';
const route = useRoute();
const router = useRouter();

const businessId = Number(route.params.id);
const products = ref([]);

onMounted(async () => {
  try {
    const res = await api.getTouristProductsByBusiness(businessId);
    products.value = res.data.data;
  } catch (err) {
    console.error('Failed to load products', err);
  }
});

const goBack = () => {
  router.back();
};
</script>

<style scoped>
</style>
