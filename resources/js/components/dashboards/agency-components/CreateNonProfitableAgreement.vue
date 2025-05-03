<template>
  <div class="p-3 bg-primary">
    <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
    
    <h5 class="text-light">Datos del responsable</h5>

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

    <h5 class="text-light">Datos del alojamiento</h5>
    <div class="row">
      <FormInputField name="name" label="Nombre del alojamiento" initialValue="" className="col-12">
        <template #input="{ field }">
          <InputText v-bind="field" inputId="firstName" class="w-100" />
        </template>
      </FormInputField>
    </div>

    <div class="row">
      <CitiesSelect className="col-12"/>
    </div>
    <div class="row">
      <AddressField className="col-6"/>
      <PostalCodeField className="col-6"/> 
    </div>
    <h5 class="text-light">Datos del Convenio</h5>
    <DateRangeField />
    <div class="">
      <Button type="submit" severity="secondary" label="Enviar" class="mt-4 col-12" />
    </div>
  </Form>
  </div>
</template>

<script setup>
import { Form } from '@primevue/forms';
import { Button, InputText } from 'primevue'; // Add InputText here
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { ref, reactive } from 'vue';
import api from '@/js/services/api';
import { resolver } from '@/js/validations/formValidations.js';
import { useToast } from 'primevue/usetoast';
import FormInputField from '../../common/form-fields/FormInputField.vue';
import {
  CitiesSelect, DateRangeField, 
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
  formValues.profitable = false; // This field defines the aggrement as non profitable in the db. Is the only difference with the componentAccomodationAgreement
  try {
    const response = await api.createAgreement(formValues);

    // Show success toast
    toast.add({
      severity: 'success',
      summary: 'Success',
      detail: 'Convenio creado satisfactoriamente!',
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