<template>
  <div class="col-12 mb-3 text-center d-flex flex-row">
        <div class="w-50 bg-primary text-white h3">Plan</div>
        <div class="w-50 bg-secondary text-white h3">Global</div>
      </div>
  <div class="p-3 component-main">
    <div class="row">
      <div class="col-md-6 col-lg-4 mb-4" v-for="business in businesses" :key="business.id">
        <router-link
          :to="{ name: 'tourist-business-products', params: { id: business.id } }"
          custom
          v-slot="{ navigate }"
        >
          <Card
            class="product-card h-100 d-flex align-items-center justify-content-center"
            @click="navigate"
            style="cursor: pointer;"
          >
            <template #header>
              <img
                v-if="business.logo"
                :src="`/storage/${business.logo.file_path}`"
                :alt="`${business.name} logo`"
                class="business-logo"
              />
            </template>
            <template #title>
              <div class="d-flex justify-content-center align-items-center h-100">
                <h5 class="mb-0">{{ business.name }}</h5>
              </div>
            </template>
          </Card>
        </router-link>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Card } from 'primevue';
import { computed } from 'vue';
import { useBusinessStore } from '@/js/stores/business';

const businessStore = useBusinessStore();
const businesses = computed(() => businessStore.businesses);
</script>

<style scoped>
.product-card {
  position: relative;
  transition: transform 0.2s, box-shadow 0.2s;
}

.business-logo {
  width: 100%;
  height: 180px;
  object-fit: cover;
}

.product-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 5px 15px rgba(0,0,0,0.1);
}
</style>
