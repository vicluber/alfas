<template>
  <div class="p-3 component-main">
    <BaseForm @submit="onFormSubmit" autocomplete="off" >
      
      <div class="row">
        <h5>Datos del responsable</h5>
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

      <CountrySelect @select="onCountrySelect" />

      <transition>
        <HomeTown
          v-if="showState"
          @state-selected="onStateSelect"
          @city-selected="onCitySelect"
        />
      </transition>

      <transition>
        <div v-if="showAddress" class="row">
          <AddressField className="col-6"/>
          <PostalCodeField className="col-6"/>
        </div>
      </transition>

      <hr>
      <div class="row">
        <h5>Datos del alojamiento</h5>
      </div>

      <div class="row"></div>

      <div class="row">
        <TextField name="name" label="Nombre del alojamiento" className="col-12" />
      </div>

      <div class="row">
        <AddressField name='location' className="col-12"/>
      </div>

      <HomeTown />

      <div class="row">
        <PostalCodeField name='business_postal_code' className="col-12"/>
      </div>

      <hr>
      <div class="row">
        <h5>Datos del Convenio</h5>
      </div>

      <DateRangeField />

      <div class="">
        <Button type="submit" label="Enviar" class="mt-4 col-12" />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
// PrimeVue button component used for form submission
import { Button } from 'primevue';
import api from '@/js/services/api';
import { useToast } from 'primevue/usetoast';
import {
  HomeTown, DateRangeField, TextField,
  FirstNameField, LastNameField, EmailField, AddressField, PostalCodeField, TaxNumberField,
  CountrySelect
} from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { ref } from 'vue';

const toast = useToast();

const showState = ref(false)
const showAddress = ref(false)

const onCountrySelect = (country) => {
  showState.value = country?.country_name === 'Argentina'
  if (!showState.value) {
    showAddress.value = false
  }
}

const onStateSelect = () => {}

const onCitySelect = () => {
  showAddress.value = true
}

const onFormSubmit = async (formValues) => {
  try {
    formValues.profitable = false; // This field defines the aggrement as non profitable in the db. Is the only difference with the componentAccommodationAgreement
    const response = await api.createAgreement(formValues);
    console.log(response)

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