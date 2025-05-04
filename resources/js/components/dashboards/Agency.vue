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
                  <p class="card-text">Estas por crear una nueva venta para un paquete de viaje. Completá los datos del
                    cliente y del paquete, y registrá la operación. La información será subida y almacenada en el
                    sistema.</p>
                  <p class="card-text"><small class="text-muted">Last updated 3 mins ago</small></p>
                </div>
                <Accordion :activeIndex="null" class="p-3 invoice-accordion">
                  <AccordionTab header="Ventas previas">
                    <InvoiceSearch class="col-6" />
                    <p class="m-0">
                      Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut
                      labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris
                      nisi ut aliquip ex ea commodo
                      consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat
                      nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt
                      mollit anim id est laborum.
                    </p>
                  </AccordionTab>

                </Accordion>
              </div>
              <div class="col-md-4 d-flex align-items-center justify-content-center">
                <router-link to="/sales/create-sale" custom v-slot="{ navigate }">
                  <Button label="Registrar Venta" severity="secondary" @click="navigate" icon="pi pi-plus"
                    class="w-75" />
                </router-link>
              </div>
            </div>
            <div class="row justify-content-center align-items-center my-3"></div>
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
                  <p class="card-text">Estás por crear un nuevo convenio con un hospedaje. Completá los datos del
                    establecimiento y los términos del acuerdo, y registrá la operación. La información será subida y
                    almacenada en el sistema para recibir la bonificación correspondiente.</p>
                  <p class="card-text"><small class="text-muted">Last updated 3 mins ago</small></p>
                </div>
              </div>
              <div class="col-md-4 d-flex align-items-center justify-content-center">
                <router-link to="/sales/create-accomodation-agreement" custom v-slot="{ navigate }">
                  <Button label="Registrar Convenio" severity="secondary" @click="navigate" icon="pi pi-file"
                    class="w-75" />
                </router-link>
              </div>
            </div>
            <div class="row justify-content-center align-items-center my-3"></div>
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
                  <p class="card-text">Estas por crear una nueva venta para un paquete de viaje. Completá los datos del
                    cliente y del paquete, y registrá la operación. La información será subida y almacenada en el
                    sistema.</p>
                  <p class="card-text"><small class="text-muted">Last updated 3 mins ago</small></p>
                </div>
              </div>
              <div class="col-md-4 d-flex align-items-center justify-content-center">
                <router-link to="/sales/create-non-profitable-agreement" custom v-slot="{ navigate }">
                  <Button label="Convenio sin fines de lucro" severity="secondary" @click="navigate" icon="pi pi-heart"
                    class="w-75" />
                </router-link>
              </div>
            </div>
            <div class="row justify-content-center align-items-center my-3"></div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import InvoiceSearch from '../common/InvoiceSearch.vue';
import { Button } from 'primevue';
import Accordion from 'primevue/accordion';
import AccordionTab from 'primevue/accordiontab';
</script>