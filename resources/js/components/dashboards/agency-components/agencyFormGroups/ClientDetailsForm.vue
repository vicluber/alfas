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
import FirstNameField from '@/js/components/common/formFields/FirstNameField.vue';
import LastNameField from '@/js/components/common/formFields/LastNameField.vue';
import EmailField from '@/js/components/common/formFields/EmailField.vue';
import AddressField from '@/js/components/common/formFields/AddressField.vue';
import PostalCodeField from '@/js/components/common/formFields/PostalCodeField.vue';
import TaxNumberField from '@/js/components/common/formFields/TaxNumberField.vue';
</script>