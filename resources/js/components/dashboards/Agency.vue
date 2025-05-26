<template>
  <div class="p-3 component-main">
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
              </div>
              <div class="col-md-4 d-flex align-items-center justify-content-center">
                <router-link to="/sales/create-sale" custom v-slot="{ navigate }">
                  <Button label="Registrar Venta" severity="secondary" @click="navigate" icon="pi pi-plus"
                    class="w-75" />
                </router-link>
              </div>
              <div class="col-md-8">
                <div class="card-body">
                    <h5 class="card-title">Buscar venta</h5>
                    <SearchBar 
                      placeholder="Buscar venta por id o por apellido..."
                      :optionLabel="option => `${option.invoice_id} - ${option.person.last_name} ${option.person.first_name}`"
                      :initialData="sales"
                      :onItemSelect="onSaleSelect"
                    />
                </div>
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
                <router-link to="/sales/create-accommodation-agreement" custom v-slot="{ navigate }">
                  <Button label="Registrar Convenio" severity="secondary" @click="navigate" icon="pi pi-file"
                    class="w-75" />
                </router-link>
              </div>
              <div class="col-md-8">
                <div class="card-body">
                    <h5 class="card-title">Buscar convenio</h5>
                                        <SearchBar 
                      placeholder="Buscar convenio por id o por comercio..."
                      :optionLabel="option => `${option.id} - ${option.business.name}`"
                      :initialData="aggreements"
                      :onItemSelect="onAgreementsSelect"
                    />
                </div>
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
              <div class="col-md-8">
                <div class="card-body">
                    <h5 class="card-title">Buscar convenio sin fines de lucro</h5>
                    <SearchBar 
                      placeholder="Buscar convenio por id o por comercio..."
                      :optionLabel="option => `${option.agreement_id} - ${option.business.name}`"
                      :initialData="aggreements"
                      :onItemSelect="onAgreementsSelect"
                    />
                </div>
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
import { Button } from 'primevue';
import SearchBar from '../common/SearchBar.vue';
import { useInvoiceStore } from '@/js/stores/invoice';
import { useAgreementStore } from '@/js/stores/agreement';
import { computed } from 'vue';
import { useRouter } from 'vue-router';

const router = useRouter();

const invoiceStore = useInvoiceStore();
const agreementStore = useAgreementStore();

const sales = computed(() => invoiceStore.invoices);
const aggreements = computed(() => agreementStore.agreements);

const onSaleSelect = (e) => {
  router.push(`/sale/details/${e.value.id}`);
};

const onAgreementsSelect = (e) => {
  router.push(`/agreement/details/${e.value.id}`);
};

</script>