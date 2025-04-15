<template>
    <div class="p-3">
      <div class="row justify-content-center align-items-center my-3">
        <InvoiceSearch class="col-6" />
      </div>
      <div class="row justify-content-center">
        <div class="col-12 col-lg-4 gap-4 mb-3">
          <DashboardsCard
            title="This is the host view"
            subtitle="Cargador datos"
            description="This is the view for allowing the Accomodation business to activate users infinite savings."
            buttonLabel="Something"
            popUpTitle="Something"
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
    </div>
  </template>
    
  <script setup>
  import InvoiceSearch from '../common/InvoiceSearch.vue';
  import CreateSale from './sales-agent-components/CreateSale.vue';
  import DashboardsCard from '../common/DashboardsCard.vue';
  import CreateAccomodationAgreement from './sales-agent-components/CreateAccomodationAgreement.vue';
  import CreateNonProfitableAgreemen from './sales-agent-components/CreateNonProfitableAgreement.vue';
  </script>
    