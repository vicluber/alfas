<template>
  <div>
    <router-link
      v-for="business in businesses"
      :key="business.id"
      :to="`/tourist/business/${business.id}/products`"
    >
      {{ business.name }}
    </router-link>
  </div>
</template>

<script setup>
import { computed } from 'vue';
import { useBusinessStore } from '@/js/stores/business';

const businessStore = useBusinessStore();
const businesses = computed(() => businessStore.businesses);
</script>
