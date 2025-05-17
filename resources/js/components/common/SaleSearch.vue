<template>
  <SearchBar 
    placeholder="Buscar venta por id o por apellido..."
    :optionLabel="option => `${option.invoice_id} - ${option.person.last_name} ${option.person.first_name}`"
    :initialData="invoices"
    :onItemSelect="onInvoiceSelect"
  />
</template>

<script setup>
import api from '@/js/services/api';
import SearchBar from '@/js/components/common/SearchBar.vue';
import router from "@/js/router"
import { onMounted, ref } from 'vue';
import { useUserStore } from '../../stores/user';


const userStore = useUserStore();
const invoices = ref([]);

onMounted(async () => {
  try {
    const response = await api.getInvoicesByAgency(userStore.agencyId);
    invoices.value = response.data;
    console.log(invoices)
  } catch (error) {
    console.error("SaleSearch Error - Loading:", error);
  }
})

const onInvoiceSelect = (e) => {
  router.push(`/sale/details/${e.value.id}`);
}
</script>
