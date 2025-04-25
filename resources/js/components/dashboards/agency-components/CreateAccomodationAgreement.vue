<template>
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="container">
    <ClientDetailsForm />

    <hr class="my-4">
    <h5>Duracion del convenio</h5>
    <div class="row">
      <StartDateField className="col-6"/>
      <FinishDateField className="col-6"/>
    </div>
  
    <div class="row">
      <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12"/>
    </div>
  </Form>
  </template>
  
  <script setup>
  
  import { Form } from '@primevue/forms';
  import { Button } from 'primevue';
  import api from "@/js/services/api"
  import { yupResolver } from '@primevue/forms/resolvers/yup';
  import { resolver } from '@/js/validations/formValidations';
  import ClientDetailsForm from './agencyFormGroups/ClientDetailsForm.vue';
  import StartDateField from '@/js/components/common/formFields/StartDateField.vue';
  import FinishDateField from '@/js/components/common/formFields/FinishDateField.vue';
      
  const onFormSubmit = (form) => {
    console.log('Formulario enviado:', form)
    if(!form.valid){
      return;
    }
  
    const formValues = {};
    for (const [key, state] of Object.entries(form.states)) {
      formValues[key] = state.value;
    }
    console.log(formValues)
    try{
      const saleResponse = api.createPlanSale(formValues);
      console.log('Venta creada:', saleResponse);
    }
    catch (err){
      console.error(err.respose?.data?.message);
    }
  }
  </script>