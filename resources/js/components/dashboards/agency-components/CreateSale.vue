<template>
  <div class="p-3 bg-primary">
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
    
    <h5 class="text-light">Datos del Cliente</h5>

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
    
    <h5 class="text-light">Datos del Paquete</h5>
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
    <div class="">
      <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12" />
    </div>
  </Form>
  </div>
</template>

<script setup>
import { Form } from '@primevue/forms';
import { Button } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { ref, reactive } from 'vue';
import api from '@/js/services/api';
import { resolver } from '@/js/validations/formValidations.js';
import { useToast } from 'primevue/usetoast';

import {
  FileUploadField, InvoiceNumberField, CitiesSelect, PriceField, DateRangeField, 
  FirstNameField, LastNameField, EmailField, AddressField, PostalCodeField, TaxNumberField
} from '@/js/components/common/form-fields';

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