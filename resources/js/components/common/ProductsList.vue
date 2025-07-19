<template>
  <div class="p-3 component-main">
    <div class="mb-3">
      <Button label="Volver" icon="pi pi-arrow-left" class="p-button-text" @click="goBack" />
    </div>
    <div class="row">
      <div class="col-md-6 col-lg-4 mb-4" v-for="product in businessProducts" :key="product.id">
        <ProductItem :product="product" />
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { computed, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import ProductItem from './ProductItem.vue';
import { useProductStore } from '@/js/stores/product';

const route = useRoute();
const router = useRouter();
const productStore = useProductStore();

const businessId = computed(() => Number(route.params.id));
const products = computed(() => productStore.products);

const businessProducts = computed(() => products.value.filter(p => p.business_id === businessId.value));

onMounted(async () => {
  if (!productStore.products.length) {
    await productStore.loadProductsForCity();
  }
});

const goBack = () => {
  router.back();
};
</script>

<style scoped>
</style>
