<template>
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
    <ClientDetailsForm />
    <hr class="my-4" />
    <PackageDetailsForm />
    <hr class="my-4" />
    <InvoiceDetailsForm />
    <!-- <FileUpload /> -->
    <div class="row">
      <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12" />
    </div>
  </Form>
</template>

<script setup>
import { Form } from '@primevue/forms';
import { Button } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import ClientDetailsForm from './CreateSaleForm/ClientDetailsForm.vue';
import PackageDetailsForm from './CreateSaleForm/PackageDetailsForm.vue';
import InvoiceDetailsForm from './CreateSaleForm/InvoiceDetailsForm.vue';
import FileUpload from './CreateSaleForm/FileUpload.vue';
import { ref, reactive } from 'vue';
import api from '@/js/services/api';
import { resolver } from '@/js/validations/formValidations.js'

const formValues = reactive({});

const onFormSubmit = async (form) => {
  console.log('Formulario enviado:', form);
  if (!form.valid) {
    return;
  }

  // Populate formValues with form data
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }

  console.log('Form values:', formValues);

  // try {
  //   const saleResponse = await api.createPlanSale(formValues);
  //   console.log('Venta creada:', saleResponse);
  //   alert('Sale created successfully!');
  // } catch (err) {
  //   console.error('Error creating sale:', err.response?.data?.message || err.message);
  //   alert('Failed to create sale.');
  // }
};
</script>