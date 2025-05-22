<template>
  <div class="p-3 component-main">
    <BaseForm @submit="onFormSubmit" autocomplete="off" >

      <div class="r">
        <h5>Datos del Cliente</h5>
      </div>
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
    
      <hr>
      <div class="row">
        <h5 class="col-12">Datos del Paquete</h5>
      </div>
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
      
      <hr>
      <div class="row">
        <h5 class="col-12">Adjuntar Factura</h5>
      </div>
      <div class="row">
        <FileUploadField name="file"/>
      </div>

      <div class="row">
        <Button
          type="submit"
          label="Enviar"
          class="mt-4 col-12"
          :disabled="!fileUploadedSuccessfully"
        />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { useToast } from 'primevue/usetoast';
import api from '@/js/services/api';
import BaseForm from '../../common/BaseForm.vue';

import {
  FileUploadField, InvoiceNumberField, CitiesSelect, PriceField, DateRangeField, 
  FirstNameField, LastNameField, EmailField, AddressField, PostalCodeField, TaxNumberField
} from '@/js/components/common/form-fields';
import { ref, provide } from 'vue';

const fileUploadedSuccessfully = ref(false);
provide('fileUploadedSuccessfully', fileUploadedSuccessfully);
const toast = useToast();

const onFormSubmit = async (formValues) => {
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
      console.log(err)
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