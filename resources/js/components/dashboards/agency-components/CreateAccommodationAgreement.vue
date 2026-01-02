<template>
  <div class="dashboard-container bg-pattern-1">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-building"></i>
          </div>
          <h1 class="dashboard-title">Crear Convenio de Alojamiento</h1>
          <p class="dashboard-subtitle">Invita a un host para establecer un convenio de alojamiento con comisión</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        <BaseForm @submit="onFormSubmit" :validation-schema="validationSchema" autocomplete="off">

          <!-- Host Invitation Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-user-plus"></i>
              <h3>Invitación al Host</h3>
            </div>
            <div class="modern-card-body">
              <EmailField className="form-field-full"/>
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
import api from '@/js/services/api';
import { useToast } from 'primevue/usetoast';
import * as yup from 'yup';
import {
  DateRangeField,
  EmailField,
} from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { Button } from 'primevue';
import { ref } from 'vue';

const toast = useToast();

const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  startDate: yup.date().required('La fecha de inicio es obligatoria'),
  finishDate: yup.date().required('La fecha de fin es obligatoria').min(yup.ref('startDate'), 'La fecha de fin debe ser posterior a la fecha de inicio')
});


const onFormSubmit = async (formValues) => {
  try {
    const payload = {
      email: formValues.email,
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