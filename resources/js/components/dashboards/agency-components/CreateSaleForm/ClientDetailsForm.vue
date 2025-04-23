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
import InvoiceNumberField from '@/js/components/common/formFields/InvoiceNumberField.vue';
import FirstNameField from '../../../common/formFields/FirstNameField.vue';
import LastNameField from '../../../common/formFields/LastNameField.vue';
import EmailField from '../../../common/formFields/EmailField.vue';
import AddressField from '../../../common/formFields/AddressField.vue';
import PostalCodeField from '../../../common/formFields/PostalCodeField.vue';
import TaxNumberField from '../../../common/formFields/TaxNumberField.vue';
</script>