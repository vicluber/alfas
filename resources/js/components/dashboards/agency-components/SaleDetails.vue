<template>
  <div v-if="isLoading" class="flex justify-content-center align-items-center" style="height: 300px;">
    <ProgressSpinner />
  </div>
  <Form v-else v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="container">
    <div class="row my-3">
      <h5 class="col-12">Datos de la venta</h5>
    </div>
    <div class="row">
      <IntegerField
        name="id"
        label="ID"
        :initialValue="person?.id"
        className="col-12 mb-3"
        :disabled="true"
      />
    </div>

    <div class="row">
      <DateRangeField
        :initialStartDate="person?.startDate"
        :initialFinishDate="person?.finishDate"
        :disabled="true"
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
      <TextField
        name="firstName"
        label="Nombre"
        :initialValue="person?.firstName"
        className="col-6"
        :disabled="true"
      />
      <TextField
        name="lastName"
        label="Apellido"
        :initialValue="person?.lastName"
        className="col-6"
        :disabled="true"
      />
    </div>

    <div class="row">
      <EmailField
        :initialValue="person?.email"
        className="col-12"
        :disabled="true"
      />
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
import IntegerField from '../../common/form-fields/IntegerField.vue';
import TextField from '../../common/form-fields/TextField.vue';
import EmailField from '../../common/form-fields/EmailField.vue';
import DateRangeField from '../../common/form-fields/DateRangeField.vue';

const route = useRoute();
const saleID = route.params.id;

const isLoading = ref(true);
const toast = useToast();

const person = ref(null)

const fetchData = async () => {
  isLoading.value = true;
  try {
      await new Promise(resolve => setTimeout(resolve, 1500)); 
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