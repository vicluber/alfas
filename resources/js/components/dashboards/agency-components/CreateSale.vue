<template>
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
    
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
        
    <hr class="my-4" />
    
    <h5>Datos del Paquete</h5>
    <div class="row">
      <CitiesSelect className="col-12"/>
    </div>

    <DateRangeField />

    <div class="row">
      <InvoiceNumberField className="col-12"/>
    </div>
    <div class="row">
      <PriceField className="col-12"/>
    </div>

    <hr class="my-4" />
    <FileUploadField />
    <div class="row">
      <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12" />
    </div>
  </Form>
</template>

<script setup>
import { Form } from '@primevue/forms';
import { Button } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { ref, reactive } from 'vue';
import api from '@/js/services/api';
import { resolver } from '@/js/validations/formValidations.js';
import { useToast } from 'primevue/usetoast';

import FileUploadField from '@/js/components/common//form-fields/FileUploadField.vue';
import InvoiceNumberField from '@/js/components/common//form-fields/InvoiceNumberField.vue';
import CitiesSelect from '@/js/components/common//form-fields/CitiesSelect.vue';
import PriceField from '@/js/components/common//form-fields/PriceField.vue';
import DateRangeField from '@/js/components/common/form-fields/DateRangeField.vue';
import FirstNameField from '@/js/components/common//form-fields/FirstNameField.vue';
import LastNameField from '@/js/components/common//form-fields/LastNameField.vue';
import EmailField from '@/js/components/common//form-fields/EmailField.vue';
import AddressField from '@/js/components/common//form-fields/AddressField.vue';
import PostalCodeField from '@/js/components/common//form-fields/PostalCodeField.vue';
import TaxNumberField from '@/js/components/common//form-fields/TaxNumberField.vue';

const formValues = reactive({});
const toast = useToast();

const onFormSubmit = async (form) => {
  if (!form.valid) {
    return;
  }

  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }

  try {
    const saleResponse = await api.createPlanSale(formValues);

    // Show success toast
    toast.add({
      severity: 'success',
      summary: 'Success',
      detail: 'Sale created successfully!',
      life: 3000,
    });
  } catch (err) {
    // Handle duplicate email error
    if (err.response?.status === 422 && err.response?.data?.message === 'The email already exists in the database.') {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'The email already exists in the database.',
        life: 3000,
      });
    } else {
      // Handle other errors
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Failed to create sale. Please try again.',
        life: 3000,
      });
    }
  }
};
</script>