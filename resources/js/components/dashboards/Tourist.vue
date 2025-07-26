<template>
  <div class="p-3 component-main">
    <div class="row">
      <router-link
        v-for="business in businesses"
        :key="business.id"
        :to="`/tourist/business/${business.id}/products`"
        class="col-md-6 col-lg-4 mb-4 text-center text-decoration-none business-link"
      >
        <div class="card h-100">
          <img
            v-if="business.logo"
            :src="`/storage/${business.logo.file_path}`"
            :alt="`${business.name} logo`"
            class="business-logo card-img-top"
          />
          <div class="card-body d-flex align-items-center justify-content-center">
            <h5 class="card-title mb-0">{{ business.name }}</h5>
          </div>
        </div>
      </router-link>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue';
import { useBusinessStore } from '@/js/stores/business';

const businessStore = useBusinessStore();
const businesses = computed(() => businessStore.businesses);
</script>

<style scoped>
.business-link {
  color: inherit;
}
.business-logo {
  width: 100%;
  height: 180px;
  object-fit: cover;
}
</style>
