<template>
  <div>
    <h5>Datos del Paquete</h5>
    <div class="row">
      <CitiesSelect className="col-12"/>
    </div>
    <div class="row">
      <StartDateField className="col-6"/>
      <FinishDateField className="col-6"/>
    </div>
    <div class="row">
      <InvoiceNumberField className="'col-12'"/>
    </div>
  </div>
</template>

<script setup>
import StartDateField from '@/js/components/common/formFields/StartDateField.vue';
import FinishDateField from '@/js/components/common/formFields/FinishDateField.vue';
import InvoiceNumberField from '@/js/components/common/formFields/InvoiceNumberField.vue';
import CitiesSelect from '@/js/components/common/formFields/CitiesSelect.vue';
</script>