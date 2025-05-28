<template>
  <div class="p-3 component-main">
    <BaseForm @submit="onFormSubmit" autocomplete="off" >

      <div class="r">
        <h5>Datos del Cliente</h5>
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
        <h5 class="col-12">Datos del Paquete</h5>
      </div>
      <DateRangeField />
      <div class="row">
        <InvoiceNumberField className="col-12"/>
      </div>
      <div class="row">
        <PriceField className="col-12"/>
      </div>
      
      <hr>
      <div class="row">
        <h5 class="col-12">Adjuntar Factura</h5>
      </div>
      <div class="row">
        <FileUploadField name="file"/>
      </div>

      <div class="row">
        <Button
          type="submit"
          label="Enviar"
          class="mt-4 col-12"
          :disabled="!fileUploadedSuccessfully"
        />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { useToast } from 'primevue/usetoast';
import { useRouter } from 'vue-router';
import api from '@/js/services/api';
import BaseForm from '../../common/BaseForm.vue';

import {
  FileUploadField, InvoiceNumberField, HomeTown, PriceField, DateRangeField,
  FirstNameField, LastNameField, EmailField, AddressField, PostalCodeField, TaxNumberField,
  CountrySelect
} from '@/js/components/common/form-fields';
import { ref, provide } from 'vue';

const fileUploadedSuccessfully = ref(false);
provide('fileUploadedSuccessfully', fileUploadedSuccessfully);
const toast = useToast();
const router = useRouter();

const showState = ref(false)
const showAddress = ref(false)

const onCountrySelect = (country) => {
  showState.value = country?.country_name === 'Argentina'
  if (!showState.value) {
    showAddress.value = false
  }
}

const onStateSelect = () => {
  // state selected -> show city handled inside HomeTown, but we wait for city selected
}

const onCitySelect = () => {
  showAddress.value = true
}

const onFormSubmit = async (formValues) => {
  try {
    console.log(formValues)
    const saleResponse = await api.createPlanSale(formValues);
    
    // Assuming the sale ID is in saleResponse.data.id
    const saleId = saleResponse.data?.sale_id;
    if (saleId) {
      toast.add({
        severity: 'success',
        summary: 'Éxito',
        detail: '¡Venta creada exitosamente! Redirigiendo...',
        life: 3000,
      });

      setTimeout(() => {
        router.push(`/sale/details/${saleId}`);
      }, 1000); 
    }
  } catch (err) {
    if (err.response?.status === 422 && err.response?.data?.message === 'The email already exists in the database.') {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'El correo electrónico ya existe en la base de datos.',
        life: 3000,
      });
    } else {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Error al crear la venta. Por favor, inténtelo de nuevo.',
        life: 3000,
      });
    }
  }
};
</script>