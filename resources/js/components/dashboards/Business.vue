<template>
    <div class="p-3">
        <div class="row justify-content-center align-items-center my-3">
            <ProductSearch class="col-6" />
        </div>
        <div class="row justify-content-center">
        <div class="col-12 col-lg-4 gap-4 mb-3">
            <DashboardsCard
            title="Producto"
            subtitle="Cargador datos"
            description="Vas a crear uno de los productos que ofrecés con un descuento aplicado. Ingresá los detalles del producto y del beneficio, y confirmá para guardar la información en el sistema."
            buttonLabel="Registrar Producto con descuento"
            popUpTitle="Nuevo producto"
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
  import ProductSearch from '../common/ProductSearch.vue';
  import CreateSale from './sales-agent-components/CreateSale.vue';
  import DashboardsCard from '../common/DashboardsCard.vue';
  import CreateAccomodationAgreement from './sales-agent-components/CreateAccomodationAgreement.vue';
  import CreateNonProfitableAgreemen from './sales-agent-components/CreateNonProfitableAgreement.vue';
  </script>
    