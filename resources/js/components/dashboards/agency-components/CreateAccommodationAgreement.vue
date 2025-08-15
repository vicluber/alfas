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

      <hr>
      <div class="row">
        <h5>Ubicación (compartida para responsable y alojamiento)</h5>
      </div>

      <Location />

      <hr>
      <div class="row">
        <h5>Datos del alojamiento</h5>
      </div>

      <div class="row">
        <TextField name="name" label="Nombre del alojamiento" className="col-12" />
      </div>

      <hr>
      <div class="row">
        <h5>Datos del Convenio</h5>
      </div>

      <DateRangeField/>

      <div class="row">
        <Button type="submit" label="Enviar" class="mt-4 col-12" />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import api from '@/js/services/api';
import { useToast } from 'primevue/usetoast';
import {
  DateRangeField, TextField,
  FirstNameField, LastNameField, EmailField, TaxNumberField,
  Location
} from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { Button } from 'primevue';
import { ref } from 'vue';

const toast = useToast();


const onFormSubmit = async (formValues) => {
  try {
    const payload = {
      firstName: formValues.firstName,
      lastName: formValues.lastName,
      email: formValues.email,
      taxNumber: formValues.taxNumber,
      name: formValues.name,
      address: formValues.address,
      business_postal_code: formValues.postalCode,
      postalCode: formValues.postalCode,
      city_id: formValues.city?.id,
      state_id: formValues.state?.id,
      startDate: formValues.startDate,
      finishDate: formValues.finishDate,
      profitable: true,
    };
    const response = await api.createAgreement(payload);
    // Show success toast
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: '¡Convenio creado satisfactoriamente e invitación enviada!',
      life: 3000,
    });
  } catch (err) {
    // Handle duplicate email error
    if (err.response?.status === 422 && err.response?.data?.message === 'The email already exists in the database.') {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'El correo electrónico ya existe en la base de datos.',
        life: 3000,
      });
    } else {
      // Handle other errors
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Error al crear la venta. Por favor, intenta de nuevo.',
        life: 3000,
      });
    }
  }
};
</script>