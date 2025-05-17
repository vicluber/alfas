<template>
  <div v-if="isLoading" class="flex justify-content-center align-items-center" style="height: 300px;">
    <ProgressSpinner />
  </div>
  <Form v-else v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="container">
    <div class="row my-3">
      <h5 class="col-12">Datos de la venta</h5>
    </div>
    <div class="row">
      <FormField v-slot="$field" name="id" :initialValue="person?.id" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputNumber  
            name="id" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">ID</label>
        </FloatLabel>
        <Message v-if="$form.id?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
      </div>

    <div class="row">
      <DateField
        name="startDate"
        label="Fecha de inicio"
        initialValue=""
        :className="className ? `col-6 ${className}` : 'col-6'"
        :minDate="today"
      />

      <DateField
        name="finishDate"
        label="Fecha final"
        initialValue=""
        :className="className ? `col-6 ${className}` : 'col-6'"
        :minDate="today"
      />
    </div>

    <div class="row">
      <FormField v-slot="$field" name="destiny" :initialValue="person?.destiny" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="destiny" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">Destino</label>
        </FloatLabel>
        <Message v-if="$form.destiny?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="price" :initialValue="person?.price" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputNumber  
            name="price" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">Precio</label>
        </FloatLabel>
        <Message v-if="$form.price?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
    </div>

    <!-- ACA DEBERIA IR EL ARCHIVO DE LA FACTURA ADJUNTO -->
    <!-- <div class="row">
      <FormField v-slot="$field" name="invoice" :initialValue="person?.invoice" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="invoice" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">Factura</label>
        </FloatLabel>
        <Message v-if="$form.invoice?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
    </div> -->
    

    <div class="row my-3">
      <h5 class="col-12">Datos del cliente</h5>
    </div>

    <div class="row">
        <FormField v-slot="$field" name="firstName" :initialValue="person?.firstName" class="col-6 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="firstName" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">Nombre</label>
        </FloatLabel>
        <Message v-if="$form.firstName?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
      <FormField v-slot="$field" name="lastName" :initialValue="person?.lastName" class="col-6 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="lastName" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">Apellido</label>
        </FloatLabel>
        <Message v-if="$form.lastName?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="email" :initialValue="person?.email" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="email" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">Email</label>
        </FloatLabel>
        <Message v-if="$form.email?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <Button type="submit" severity="secondary" label="Actualizar" class="mt-4 col-12"/>
    </div>
  </Form>

</template>


<script setup>

import { resolver } from '@/js/validations/formValidations';
import router from "@/js/router"
import { onMounted, ref } from 'vue';
import { Form, FormField } from '@primevue/forms';
import { Button, InputNumber, FloatLabel, InputText, Message, ProgressSpinner, useToast } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import DateField from '../../common/form-fields/DateField.vue';
import { useRoute } from 'vue-router';

const route = useRoute();
const saleID = route.params.id;

const isLoading = ref(true);
const toast = useToast();

const person = ref(null)

const fetchData = async () => {
  isLoading.value = true;
  try {
      await new Promise((resolve, reject) => {
        setTimeout(() => {
          // En lugar de resolver, rechazamos la promesa para simular un error
          reject(new Error("Simulated API Error: Failed to fetch data."));
        }, 1500);
      });    
      person.value = {
      id: saleID || 20, // Usar saleID si está disponible
      firstName: 'Juan',
      lastName: 'Pérez',
      email: 'juan.perez@gmail.com',
      destiny: 'BARILOCHE',
      price: 400000,
      startDate: new Date(), // Ejemplo de fecha
      finishDate: new Date(new Date().setDate(new Date().getDate() + 7)) // Ejemplo de fecha
    };
    isLoading.value = false;
  } catch (error) {
    console.error("Error fetching sale data:", error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Failed to get sale.',
      life: 3000,
    });
    router.push('/')
    // Manejar el error, quizás mostrar un mensaje al usuario
  }
};


onMounted(() => {
  fetchData();
});

const onFormSubmit = (form) => {
  console.log('Formulario enviado:', form)
  if(!form.valid){
    return;
  }

  const formValues = {};
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }
  console.log('Valores formulario:', formValues)
  try{
    // const saleResponse = api.createPlanSale(formValues);
    console.log('Venta creada:', saleResponse);
  }
  catch (err){
    console.error(err.respose?.data?.message);
  }
}
</script>