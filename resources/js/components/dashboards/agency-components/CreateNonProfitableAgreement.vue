<template>
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="container">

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
        
    <hr class="my-4">

    <h5>Datos del Paquete</h5>

    <div class="row">
      <StartDateField className="col-6"/>
      <FinishDateField className="col-6"/>
    </div>

    <div class="row">
      <PriceField className="col-12"/>
    </div>

    <div class="row">
      <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12"/>
    </div>
  </Form>
  </template>
  
  <script setup>
  
  import { Form, FormField } from '@primevue/forms';
  import { Button, DatePicker, FloatLabel, InputNumber, InputText, Message } from 'primevue';
  import api from "@/js/services/api"
  import { yupResolver } from '@primevue/forms/resolvers/yup';
  import { resolver } from '@/js/validations/formValidations';

  import PriceField from '@/js/components/common//form-fields/PriceField.vue';
  import FirstNameField from '@/js/components/common//form-fields/FirstNameField.vue';
  import LastNameField from '@/js/components/common//form-fields/LastNameField.vue';
  import EmailField from '@/js/components/common//form-fields/EmailField.vue';
  import AddressField from '@/js/components/common//form-fields/AddressField.vue';
  import PostalCodeField from '@/js/components/common//form-fields/PostalCodeField.vue';
  import TaxNumberField from '@/js/components/common//form-fields/TaxNumberField.vue';
  
  const today = new Date();
  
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