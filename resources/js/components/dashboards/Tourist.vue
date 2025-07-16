<template>
  <div class="col-12 mb-3 text-center d-flex flex-row">
        <div class="w-50 bg-primary text-white h3">Plan</div>
        <div class="w-50 bg-secondary text-white h3">Global</div>
      </div>
  <div class="p-3 component-main">
    <div class="row">
      <div class="col-md-6 col-lg-4 mb-4" v-for="business in businesses" :key="business.id">
        <Card class="product-card h-100 d-flex align-items-center justify-content-center">
          <template #title>
            <div class="d-flex justify-content-center align-items-center h-100">
              <h5 class="mb-0">{{ business.name }}</h5>
            </div>
          </template>
        </Card>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Card } from 'primevue';
import { onMounted, computed } from 'vue';
import { useBusinessStore } from '@/js/stores/business';

const businessStore = useBusinessStore();
const businesses = computed(() => businessStore.businesses);

onMounted(() => {
  businessStore.loadBusinessesForCity();
});
</script>

<style scoped>
.product-card {
  position: relative;
  transition: transform 0.2s, box-shadow 0.2s;
}

.product-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 5px 15px rgba(0,0,0,0.1);
}
</style>
