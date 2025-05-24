<template>
    <div class="p-3">
      <!-- Dashboard Actions Row -->
      <div class="row justify-content-center mb-4">
        <div class="col-12">
          <div class="d-flex flex-wrap justify-content-center gap-3">
            <router-link to="/sales/create-sale" custom v-slot="{ navigate }">
              <Button label="Registrar Venta" severity="secondary" @click="navigate" icon="pi pi-plus" />
            </router-link>
            
            <router-link to="/sales/create-accommodation-agreement" custom v-slot="{ navigate }">
              <Button label="Registrar Convenio" severity="secondary" @click="navigate" icon="pi pi-file" />
            </router-link>
            
            <router-link to="/sales/create-non-profitable-agreement" custom v-slot="{ navigate }">
              <Button label="Convenio sin fines de lucro" severity="secondary" @click="navigate" icon="pi pi-heart" />
            </router-link>
          </div>
        </div>
      </div>
    </div>
  </template>
  
  <script setup>
  import { Button } from 'primevue';
  </script>