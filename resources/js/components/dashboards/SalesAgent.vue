<template>
  <div class="row justify-content-center align-items-center" style="min-height: 10vh;">
    <InvoiceSearch class="col-6" />\
  </div>
  <div class="row justify-content-center">
    <div class="col-12 col-md-6 d-flex justify-content-center flex-wrap gap-4">
      <DashboardsCard
        title="Nueva venta"
        subtitle="Cargador datos"
        description="Estas por crear una nueva venta para un paquete de viaje. Completá los datos del cliente y del paquete, y registrá la operación. La información será subida y almacenada en el sistema."
        buttonLabel="Registrar Venta"
        popUpTitle="Nueva venta"
        >
          <CreateSale />
      </DashboardsCard>
    </div>
  </div>
  <div class="row">
    <div class="col-12">
      <router-view name="salesAgent" />
    </div>
  </div>
</template>
  
<script setup>
import InvoiceSearch from '../common/InvoiceSearch.vue';
import CreateSale from './sales-agent-components/CreateSale.vue';
import DashboardsCard from '../common/DashboardsCard.vue';


</script>
  