<template>
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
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
          <label for="in_label">CUIL</label>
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
      <FormField v-slot="$field" name="address" initialValue="" class="col-12 col-md-7 mb-3">
        <FloatLabel variant="in">
          <InputText 
            name="address" 
            inputId="in_label"
            class="w-100" 
          />
          <label for="in_label">Direccion</label>
        </FloatLabel>

        <Message v-if="$form.address?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.address.error?.message }}</Message>
      </FormField>

      <FormField v-slot="$field" name="postalCode" initialValue="" class="col-12 col-md-5 mb-3">
        <FloatLabel variant="in">
          <InputNumber 
            name="postalCode" 
            inputId="in_label" 
            :min="0"
            :max="100000"
            class="w-100"
          />
          <label for="in_label">Codidgo postal</label>
        </FloatLabel>

        <Message v-if="$form.postalCode?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.postalCode.error?.message }}</Message>
      </FormField>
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
      <div class="col-12 mt-0 mb-3">

        <FormField v-slot="$field" name="city" class="col-12 bm-3">
          <FloatLabel variant="in">
            <AutoComplete
              name="city"
              v-model="localValue"
              :suggestions="filteredCities"
              @complete="search"
              optionLabel="name"
              :inputProps="{ autocomplete: 'off' }"
              placeholder="Seleccioná una ciudad"
              class="w-100"
              dropdown
            />
          </FloatLabel>
          <Message v-if="$form.city?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.city.error?.message }}</Message>
        </FormField>
      </div>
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
                label="Upload" 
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
import { Button, DatePicker, FloatLabel, InputNumber, InputText, Message, FileUpload, useToast, AutoComplete } from 'primevue';
import api from "@/js/services/api"
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { resolver } from '@/js/validations/formValidations';
import { onMounted, ref, watch } from 'vue';

const toast = useToast();
const fileupload = ref();
const today = new Date();
const upload = () => {
  fileupload.value.upload();
};

const localValue = ref(props.modelValue)
const cities = ref([])

const filteredCities = ref([])

const fetchCities = async () => {
  try {
    const res = await api.getCities()
    console.log('Respuesta de API', res)
    cities.value = res.data.data
  } catch (err) {
    console.error('Error al traer ciudades', err)
    cities.value = []
  }
  console.log('Cities', cities.value)
}

onMounted ( () => {
  fetchCities()
})

watch(() => props.modelValue, (val) => {
  localValue.value = val
})

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredCities.value = cities.value.filter(city =>
    city.name.toLowerCase().includes(query)
  )
}

const selectedCity = ref(null)

const onUpload = () => {
  toast.add({ severity: 'info', summary: 'Success', detail: 'File Uploaded', life: 3000 });
};
const onFormSubmit = (form) => {
  console.log('Formulario enviado:', form)
  console.log('Ciudad seleccionada:', selectedCity)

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

