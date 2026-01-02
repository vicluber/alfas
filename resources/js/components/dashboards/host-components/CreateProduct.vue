<template>
    <Form v-slot="$form" :resolver="yupResolver(validationSchema)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
      <div class="row my-3">
        <h5 class="col-12">Datos del Cliente</h5>
      </div>
  
      <div class="row">
        <FormField v-slot="$field" name="firstName" initialValue="" class="col-12 col-md-6 mb-3">
          <FloatLabel variant="in">
            <InputText 
              name="firstName" 
              inputId="in_label" 
              class="w-100"
            />
            <label for="in_label">Nombre</label>
          </FloatLabel>
          <Message v-if="$form.firstName?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.firstName.error?.message }}</Message>
        </FormField>
  
        <FormField v-slot="$field" name="lastName" initialValue="" class="col-12 col-md-6 mb-3">
          <FloatLabel variant="in">
            <InputText 
              name="lastName" 
              inputId="in_label"
              class="w-100"
            />
            <label for="in_label">Apellido</label>
          </FloatLabel>
          <Message v-if="$form.lastName?.invalid" class="mt-3"severity="error" size="small" variant="simple">{{ $form.lastName.error?.message }}</Message>
        </FormField>
      </div>
  
      <div class="row">
        <FormField v-slot="$field" name="taxNumber" initialValue="" class="col-12 mb-3">
          <FloatLabel variant="in">
            <InputNumber 
              name="taxNumber" 
              inputId="in_label" 
              :min="0"
              class="w-100"
            />
            <label for="in_label">CUIT</label>
          </FloatLabel>
          <Message v-if="$form.taxNumber?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.taxNumber.error?.message }}</Message>
        </FormField>
      </div>
      <div class="row">
        <FormField v-slot="$field" name="email" initialValue="" class="col-12 mb-3">
          <FloatLabel variant="in">
            <InputText 
              name="email" 
              inputId="in_label" 
              class="w-100"
            />
            <label for="in_label">Email</label>
          </FloatLabel>
  
          <Message v-if="$form.email?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.email.error?.message }}</Message>
        </FormField>
      </div>
      <div class="row">
      </div>
  
      <hr class="my-4">
      
      <div class="row">
        <h5 class="col-12 mt-0 mb-3">Datos del Paquete</h5>
      </div>
  
      <div class="row">
        <FormField v-slot="$field" name="startDate" initialValue="" class="col-12 col-md-6 mb-3">
          <FloatLabel variant="in">
            <DatePicker
              name="startDate"
              showIcon
              :minDate="today"  
              inputId="in_label" 
              iconDisplay="input"
              :dateFormat="'dd-mm-yy'"
              class="w-100"
            />
            <label for="in_label">Fecha de inicio</label>
          </FloatLabel>
          <Message v-if="$form.startDate?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.startDate.error?.message }}</Message>
        </FormField>
  
        <FormField v-slot="$field" name="finishDate" initialValue="" class="col-12 col-md-6 mb-3">
          <FloatLabel variant="in">
            <DatePicker
              name="finishDate"
              showIcon
              :minDate="$form.startDate?.value || today"
              inputId="in_label" 
              iconDisplay="input"
              :dateFormat="'dd-mm-yy'"
              class="w-100"
            />
            <label for="in_label">Fecha final</label>
          </FloatLabel>
          <Message v-if="$form.finishDate?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.finishDate.error?.message }}</Message>
        </FormField>
      </div>
  
      <div class="row">
        <FormField v-slot="$field" name="price" initialValue="" class="col-12 mb-3">
          <FloatLabel variant="in">
            <InputNumber 
            name="price" 
            inputId="in_label" 
            mode="currency" 
            currency="ARS" 
            locale="en-AR" 
            :min="0"
            class="w-100"
            />
          <label for="in_label">Precio</label>
        </FloatLabel>
  
        <Message v-if="$form.price?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.price.error?.message }}</Message>
      </FormField>
      </div>
  
      <div class="row">
        <h5 class="col-12 mt-0 mb-3">Datos de factura</h5>
      </div>
  
      <div class="row align-items-end align-items-center">
        <!-- Numero de factura input -->
        <FormField v-slot="$field" name="firstName" initialValue="" class="col-12 col-md-6 mb-3">
          <FloatLabel variant="in">
            <InputText 
              v-bind="$field"
              inputId="in_label_factura"
              class="w-100"
            />
            <label for="in_label_factura">Numero de factura</label>
          </FloatLabel>
          <Message 
            v-if="$form.firstName?.invalid" 
            class="mt-3" 
            severity="error" 
            size="small" 
            variant="simple"
          >
            {{ $form.firstName.error?.message }}
          </Message>
        </FormField>
  
        <!-- FileUpload + Button side by side -->
        <div class="col-12 col-md-6 mb-3">
            <Toast />
            <div class="row">
              <div class="col-8">
                <FileUpload 
                  ref="fileupload" 
                  mode="basic" 
                  name="demo[]" 
                  url="/api/upload" 
                  accept="image/*" 
                  :maxFileSize="1000000" 
                  @upload="onUpload" 
                />
              </div>
              <div class="col-4">
                <Button
                  label="Subir"
                  @click="upload"
                  severity="secondary"
                />
              </div>
            </div>
        </div>
      </div>
      <div class="row">
        <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12"/>
      </div>
    </Form>
  </template>
  
  <script setup>
  
import { Form, FormField } from '@primevue/forms';
import { Button, DatePicker, FloatLabel, InputNumber, InputText, Message, FileUpload, useToast } from 'primevue';
import api from "@/js/services/api"
import { yupResolver } from '@primevue/forms/resolvers/yup';
import * as yup from 'yup';
import { ref } from 'vue';

const validationSchema = yup.object({
  firstName: yup.string().max(20, 'Máximo 20 caracteres').required('El nombre es obligatorio'),
  lastName: yup.string().max(20, 'Máximo 20 caracteres').required('El apellido es obligatorio'),
  taxNumber: yup.string().max(20, 'Máximo 20 caracteres'),
  email: yup.string().email('Email no es valido').matches(/\.[a-zA-Z]{2,}$/, 'Email no es valido').required('El email es obligatorio'),
  startDate: yup.date().typeError('La Fecha de Inicio es obligatoria').required('La Fecha de Inicio es obligatoria'),
  finishDate: yup.date().typeError('La Fecha de Finalizacion es obligatoria').required('La Fecha de Finalizacion es obligatoria'),
  price: yup.number().positive().typeError('El precio es obligatorio').required('El precio es obligatorio')
});
  const toast = useToast();
  const fileupload = ref();
  const today = new Date();
  const upload = () => {
    fileupload.value.upload();
  };
  
  const onUpload = () => {
    toast.add({ severity: 'info', summary: 'Éxito', detail: 'Archivo subido', life: 3000 });
  };
  const onFormSubmit = (form) => {
    console.log('Formulario enviado:', form)
    if(!form.valid){
      return;
    }
  
    const formValues = {};
    for (const [key, state] of Object.entries(form.states)) {
      formValues[key] = state.value;
    }
    
    if (uploadedFileData.value) {
      formValues.file = uploadedFileData.value;
    }
    
    try{
      const saleResponse = api.createPlanSale(formValues);
      console.log('Venta creada:', saleResponse);
    }
    catch (err){
      console.error(err.respose?.data?.message);
    }
  }
  </script>
  
  