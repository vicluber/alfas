<template>
  <div class="p-3 bg-light">
    <div class="row">
    <div class="col-12">
      <div>
        <div class="card mb-3">
        <div class="row g-0">
          
          <div class="col-md-8">
            <div class="card-body">
              <h5 class="card-title">Venta</h5>
              <p class="card-text">Estas por crear una nueva venta para un paquete de viaje. Completá los datos del cliente y del paquete, y registrá la operación. La información será subida y almacenada en el sistema.</p>
              <p class="card-text"><small class="text-muted">Last updated 3 mins ago</small></p>
            </div>
          </div>
          <div class="col-md-4 d-flex align-items-center justify-content-center">
            <router-link to="/sales/create-sale" custom v-slot="{ navigate }">
              <Button label="Registrar Venta" severity="secondary" @click="navigate" icon="pi pi-plus" class="w-75" />
            </router-link>
          </div>
        </div>
      </div>
      </div>
    </div>
    <div class="col-12">
      <div>
        <div class="card mb-3">
        <div class="row g-0">
          <div class="col-md-8">
            <div class="card-body">
              <h5 class="card-title">Convenio</h5>
              <p class="card-text">Estás por crear un nuevo convenio con un hospedaje. Completá los datos del establecimiento y los términos del acuerdo, y registrá la operación. La información será subida y almacenada en el sistema para recibir la bonificación correspondiente.</p>
              <p class="card-text"><small class="text-muted">Last updated 3 mins ago</small></p>
            </div>
          </div>
          <div class="col-md-4 d-flex align-items-center justify-content-center">
            <router-link to="/sales/create-accomodation-agreement" custom v-slot="{ navigate }">
              <Button label="Registrar Convenio" severity="secondary" @click="navigate" icon="pi pi-file" class="w-75" />
            </router-link>
          </div>
        </div>
      </div>
      </div>
    </div>
    <div class="col-12">
      <div>
        <div class="card mb-3">
        <div class="row g-0">
          <div class="col-md-8">
            <div class="card-body">
              <h5 class="card-title">Convenio sin fines de lucro</h5>
              <p class="card-text">Estas por crear una nueva venta para un paquete de viaje. Completá los datos del cliente y del paquete, y registrá la operación. La información será subida y almacenada en el sistema.</p>
              <p class="card-text"><small class="text-muted">Last updated 3 mins ago</small></p>
            </div>
          </div>
          <div class="col-md-4 d-flex align-items-center justify-content-center">
            <router-link to="/sales/create-non-profitable-agreement" custom v-slot="{ navigate }">
              <Button label="Convenio sin fines de lucro" severity="secondary" @click="navigate" icon="pi pi-heart" class="w-75" />
            </router-link>
          </div>
        </div>
      </div>
      </div>
    </div>
  </div>
  </div>
</template>
  
<script setup>
import InvoiceSearch from '../common/InvoiceSearch.vue';
import CreateSale from './agency-components/CreateSale.vue';
import DashboardsCard from '../common/DashboardsCard.vue';
import CreateAccomodationAgreement from './agency-components/CreateAccomodationAgreement.vue';
import CreateNonProfitableAgreemen from './agency-components/CreateNonProfitableAgreement.vue';
import { Button } from 'primevue'; // Import the Button component
</script>
