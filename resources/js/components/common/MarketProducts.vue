<template>
  <div class="component-main">
    <div class="row">
      <div class="col-md-6 col-lg-4 mb-4" v-for="mp in marketProducts" :key="mp.id">
        <ProductItem 
          :product="mp.product" 
          :isMarketplace="true"
          :marketProductId="mp.id"
        />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import ProductItem from './ProductItem.vue';
import api from '@/js/services/api';

const marketProducts = ref([]);

onMounted(async () => {
  try {
    const res = await api.getMarketProducts();
    marketProducts.value = res.data.data;
  } catch (err) {
    console.error('Failed to load market products', err);
  }
});
</script>

<style scoped>
</style>
