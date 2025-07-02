<template>
  <SearchBar
    placeholder="Buscar venta por ID"
    :optionLabel="option => `${option.invoice_id}`"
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
