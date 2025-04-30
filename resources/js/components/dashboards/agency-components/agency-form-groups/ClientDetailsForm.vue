<template>
  <div>
    <h5>Datos del Cliente</h5>
    <div class="row">
      <FirstNameField className="col-6"/>
      <LastNameField className="col-6"/>
    </div>
    <div class="row">
      <EmailField className="col-12"/>
    </div>
    <div class="row">
      <TaxNumberField className="col-12"/>
    </div>
    <div class="row">
      <AddressField className="col-6"/>
      <PostalCodeField className="col-6"/> 
    </div>
  </div>
</template>

<script setup>
import FirstNameField from '@/js/components/common//form-fields/FirstNameField.vue';
import LastNameField from '@/js/components/common//form-fields/LastNameField.vue';
import EmailField from '@/js/components/common//form-fields/EmailField.vue';
import AddressField from '@/js/components/common//form-fields/AddressField.vue';
import PostalCodeField from '@/js/components/common//form-fields/PostalCodeField.vue';
import TaxNumberField from '@/js/components/common//form-fields/TaxNumberField.vue';
</script>