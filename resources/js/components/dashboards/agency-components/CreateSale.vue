<template>
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
    
    <ClientDetailsForm />
    <hr class="my-4" />
    
    <h5>Datos del Paquete</h5>
    <div class="row">
      <CitiesSelect className="col-12"/>
    </div>
    <div class="row">
      <StartDateField className="col-6"/>
      <FinishDateField className="col-6"/>
    </div>
    <div class="row">
      <InvoiceNumberField className="col-12"/>
    </div>
    <div class="row">
      <PriceField className="col-12"/>
    </div>

    <hr class="my-4" />
    <FileUploadForm />
    <div class="row">
      <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12" />
    </div>
  </Form>
</template>

<script setup>
import { Form } from '@primevue/forms';
import { Button } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import ClientDetailsForm from './agencyFormGroups/ClientDetailsForm.vue';
import FileUploadForm from './agencyFormGroups/FileUploadForm.vue';
import { ref, reactive } from 'vue';
import api from '@/js/services/api';
import { resolver } from '@/js/validations/formValidations.js'

import StartDateField from '@/js/components/common/formFields/StartDateField.vue';
import FinishDateField from '@/js/components/common/formFields/FinishDateField.vue';
import InvoiceNumberField from '@/js/components/common/formFields/InvoiceNumberField.vue';
import CitiesSelect from '@/js/components/common/formFields/CitiesSelect.vue';
import PriceField from '../../common/formFields/PriceField.vue';

const formValues = reactive({});

const onFormSubmit = async (form) => {
  console.log('Formulario enviado:', form);
  if (!form.valid) {
    return;
  }

  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }

  console.log('Form values:', formValues);

  try {
    const saleResponse = await api.createPlanSale(formValues);
    console.log('Venta creada:', saleResponse);
    alert('Sale created successfully!');
  } catch (err) {
    console.error('Error creating sale:', err.response?.data?.message || err.message);
    alert('Failed to create sale.');
  }
};
</script>