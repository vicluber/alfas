<template>
  <div class="dashboard-container bg-pattern-1">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-handshake"></i>
          </div>
          <h1 class="dashboard-title">Crear Convenio No Comercial</h1>
          <p class="dashboard-subtitle">Registra un nuevo convenio sin fines de lucro completando los datos del responsable y del alojamiento</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        <BaseForm @submit="onFormSubmit" :validation-schema="validationSchema" autocomplete="off">

          <!-- Responsible Person Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-user"></i>
              <h3>Datos del Responsable</h3>
            </div>
            <div class="modern-card-body">
              <div class="form-row">
                <TextField name="firstName" label="Nombre" className="form-field-half"/>
                <TextField name="lastName" label="Apellido" className="form-field-half"/>
              </div>
              <EmailField className="form-field-full"/>
              <TaxNumberField className="form-field-full"/>
              <div class="field-wrapper">
                <Location />
              </div>
            </div>
          </div>

          <!-- Accommodation Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-building"></i>
              <h3>Datos de la institución</h3>
            </div>
            <div class="modern-card-body">
              <TextField name="name" label="Nombre del alojamiento" className="form-field-full" />
              <div class="field-wrapper">
                <Location />
              </div>
            </div>
          </div>

          <!-- Agreement Details Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-calendar"></i>
              <h3>Datos del Convenio</h3>
            </div>
            <div class="modern-card-body">
              <div class="field-wrapper">
                <DateRangeField />
              </div>
            </div>
          </div>

          <!-- Submit Section -->
          <div class="form-actions">
            <Button
              type="submit"
              label="Crear Convenio"
              class="create-action-btn"
              icon="pi pi-check"
            />
          </div>

        </BaseForm>
      </div>
    </div>
  </div>
</template>

<script setup>
// PrimeVue button component used for form submission
import { Button } from 'primevue';
import api from '@/js/services/api';
import { useToast } from 'primevue/usetoast';
import * as yup from 'yup';
import {
  DateRangeField, TextField,
  EmailField, TaxNumberField,
  Location
} from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { ref } from 'vue';

const toast = useToast();

const validationSchema = yup.object({
  firstName: yup.string().required('El nombre es obligatorio'),
  lastName: yup.string().required('El apellido es obligatorio'),
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  taxNumber: yup.string().max(20, 'Máximo 20 caracteres'),
  state: yup.mixed().required('Debe seleccionar una provincia'),
  city: yup.mixed().required('Debe seleccionar una ciudad'),
  name: yup.string().required('El nombre del alojamiento es obligatorio'),
  startDate: yup.date().required('La fecha de inicio es obligatoria'),
  finishDate: yup.date().required('La fecha de fin es obligatoria').min(yup.ref('startDate'), 'La fecha de fin debe ser posterior a la fecha de inicio')
});


const onFormSubmit = async (formValues) => {
  try {
    const payload = {
      firstName: formValues.firstName,
      lastName: formValues.lastName,
      email: formValues.email,
      taxNumber: formValues.taxNumber,
      name: formValues.name,
      city_id: formValues.city?.id,
      state_id: formValues.state?.id,
      neighborhood_id: formValues.neighborhood?.id,
      startDate: formValues.startDate,
      finishDate: formValues.finishDate,
      profitable: false,
    };
    const response = await api.createAgreement(payload);

    // Show success toast
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: '¡Convenio creado satisfactoriamente!',
      life: 3000,
    });
  } catch (err) {
    // Handle duplicate email error
    if (err.response?.status === 422 && err.response?.data?.message === 'The email already exists in the database.') {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'El email ya existe en la base de datos.',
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