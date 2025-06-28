<template>

    <div class="d-flex justify-content-center align-items-center h-100">
      <div>
        <div class="text-center py-5">
          <img :src="logo" alt="Logo" class="logo"/>
        </div>

        <div>
          <BaseForm @submit="onFormSubmit" autocomplete="off">
            <TextField name='username' label="Usuario" />
            <FirstNameField className="col-12"/>
            <LastNameField className="col-12"/>
            <Location className="col-12"/>
            <TaxNumberField className="col-12"/>
            <EmailField className="col-12"/>
            <PasswordField className="col-12"/>
            <Button type="submit" label="Registrar" class="mt-4 col-12" />
          </BaseForm>
        </div>
      </div>
    </div>
</template>

<script setup>

import { useToast } from 'primevue/usetoast';
import api from '@/js/services/api';

import BaseForm from '../common/BaseForm.vue';
import { Button } from 'primevue';

import {
  Location, PasswordField,  FirstNameField, 
  LastNameField, EmailField, TaxNumberField,
  TextField,
} from '@/js/components/common/form-fields';

import logo from '@/assets/logo.png';

const toast = useToast();

const onFormSubmit = async (formValues) => {
  try {
    console.log(formValues)
    const response = await api.register(formValues);
    console.log(response)

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Usuario creado exitosamente! Redirigiendo...',
      life: 3000,
    });
    // redirect
  }
  catch (err) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al crear usuario. Por favor, inténtelo de nuevo.',
      life: 3000,
    });
  }

};
</script>

<style scoped>
.logo {
  width: 20%;
}
.form-control {
  color: #212529 !important;
}
.decoration-none {
  text-decoration: none !important;
}
</style>