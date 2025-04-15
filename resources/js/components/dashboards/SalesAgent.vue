<template>
  <div class="row justify-content-center align-items-center my-3">
    <InvoiceSearch class="col-6" />
  </div>
  <div class="row justify-content-center">
    <div class="col-12 col-md-4 d-flex justify-content-center flex-wrap gap-4 mb-3">
      <DashboardsCard
        title="Venta"
        subtitle="Cargador datos"
        description="Estas por crear una nueva venta para un paquete de viaje. Completá los datos del cliente y del paquete, y registrá la operación. La información será subida y almacenada en el sistema."
        buttonLabel="Registrar Venta"
        popUpTitle="Venta"
        >
          <CreateSale />
      </DashboardsCard>
    </div>
    <div class="col-12 col-md-4 d-flex justify-content-center flex-wrap gap-4 mb-3">
      <DashboardsCard
        title="Convenio"
        subtitle="Cargador datos"
        description="Estás por crear un nuevo convenio con un hospedaje. Completá los datos del establecimiento y los términos del acuerdo, y registrá la operación. La información será subida y almacenada en el sistema para recibir la bonificación correspondiente."
        buttonLabel="Registrar Convenio"
        popUpTitle="Convenio con hospedaje"
        >
          <CreateAccomodationAgreement />
      </DashboardsCard>
    </div>
    <div class="col-12 col-md-4 d-flex justify-content-center flex-wrap gap-4">
      <DashboardsCard
        title="Convenio sin fines de lucro"
        subtitle="Cargador datos"
        description="Estas por crear una nueva venta para un paquete de viaje. Completá los datos del cliente y del paquete, y registrá la operación. La información será subida y almacenada en el sistema."
        buttonLabel="Convenio sin fines de lucro"
        popUpTitle="Convenio sin fines de lucro"
        >
          <CreateNonProfitableAgreemen />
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
import CreateAccomodationAgreement from './sales-agent-components/CreateAccomodationAgreement.vue';
import CreateNonProfitableAgreemen from './sales-agent-components/CreateNonProfitableAgreement.vue';
</script>
  