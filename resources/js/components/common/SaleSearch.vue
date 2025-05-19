<template>
  <SearchBar 
    placeholder="Buscar venta por id o por apellido..."
    :optionLabel="option => `${option.invoice_id} - ${option.person.last_name} ${option.person.first_name}`"
    :initialData="invoices"
    :onItemSelect="onInvoiceSelect"
  />
</template>

<script setup>
import SearchBar from '@/js/components/common/SearchBar.vue';
import router from "@/js/router";
import { computed } from 'vue';
import { useInvoiceStore } from '@/js/stores/invoice';

const invoiceStore = useInvoiceStore();

const invoices = computed(() => invoiceStore.invoices);

const onInvoiceSelect = (e) => {
  router.push(`/sale/details/${e.value.id}`);
};
</script>
