<template>
    <SearchBar 
      placeholder="Buscar producto por título..."
      :option-label="option => `${option.invoice_id} - ${option.person.last_name} ${option.person.first_name}`"
      :getApiRequest="() => api.getInvoicesByAgency(1)"
      :onItemSelect="onItemSelect"
    />
  </template>
  
  <script setup>
  import api from '@/js/services/api';
  import SearchBar from '@/js/components/common/SearchBar.vue';
  import router from "@/js/router"
  
  const onItemSelect = (e) => {
    const id = e.value.invoice_id
    router.push(`/agency/invoices/${id}`);
  }
  </script>
  