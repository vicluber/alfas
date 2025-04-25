<template>
    <SearchBar 
      placeholder="Buscar producto por título..."
      :optionLabel="option => `${option.name}`"
      :initialData="products"
      :onItemSelect="onProductSelect"
    />
  </template>
  
  <script setup>
  import api from '@/js/services/api';
  import SearchBar from '@/js/components/common/SearchBar.vue';
  import router from "@/js/router"
  import { onMounted, ref } from 'vue';

  const products = ref(null);

  onMounted(async () => {
    try {
      const response = await api.getInvoicesByAgency(userStore.user.person.agency_id);
      products.value = response.data;
    } catch (error) {
      console.error("ProductSearch Error - Loading:", error);
    }
  })
  
  const onProductSelect = (e) => {
    const id = e.value.product
    // router.push(`/agency/invoices/${id}`);
  }
  </script>
  