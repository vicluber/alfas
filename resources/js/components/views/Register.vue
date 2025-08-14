<template>

    <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
      <div>
        <div class="text-center py-5">
          <img :src="logo" alt="Logo" class="logo"/>
        </div>

        <div>
          <BaseForm @submit="showConfirmationDialog" autocomplete="off" :reset-on-submit="false">
            <h3 class="mt-3">Datos de usuario</h3>
            <EmailField className="col-12"/>
            <div class="row">
              <PasswordField className="col-6"/>
            </div>

            <h3 class="mt-4">Datos personales</h3>
            <div class="row">
              <FirstNameField className="col-6"/>
              <LastNameField className="col-6"/>
            </div>
            <Location className="col-12"/>
            <CheckboxField name="terms" className="col-12">
              Acepto los <a href="https://alfas.com.ar/terminos-y-condiciones.html" target="_blank">términos y condiciones</a>
            </CheckboxField>
            <Button type="submit" label="Registrar" class="mt-4 col-12" />
          </BaseForm>
        </div>
      </div>
    </div>

    <!-- Confirmation Dialog -->
    <Dialog v-model:visible="showConfirmDialog" modal header="Confirmar Registro" :style="{ width: '450px' }">
      <p>¿Continuar? Algunos datos son permanentes. Verifique la información cuidadosamente antes de registrarse.</p>
      <template #footer>
        <Button label="Cancelar" @click="showConfirmDialog = false" severity="secondary" />
        <Button label="Confirmar" @click="confirmRegistration" />
      </template>
    </Dialog>

    <!-- Error Dialog -->
    <Dialog v-model:visible="showErrorDialog" modal :closable="false" header="Ya está registrado" :style="{ width: '450px' }">
      <p>{{ errorMessage }}</p>
      <template #footer>
        <Button label="Cerrar" @click="showErrorDialog = false" />
      </template>
    </Dialog>
  </template>

<script setup>

import { useToast } from 'primevue/usetoast';
import { useRouter } from 'vue-router';
import api from '@/js/services/api';

import BaseForm from '../common/BaseForm.vue';
import { Button, Dialog } from 'primevue';
import { ref } from 'vue';

import {
  Location, PasswordField,  FirstNameField,
  LastNameField, EmailField,
  CheckboxField,
} from '@/js/components/common/form-fields';

import logo from '@/assets/logo.png';

const toast = useToast();
const router = useRouter();

const showConfirmDialog = ref(false);
const showErrorDialog = ref(false);
const errorMessage = ref('');
const pendingFormValues = ref(null);

const showConfirmationDialog = (formValues) => {
  pendingFormValues.value = formValues;
  showConfirmDialog.value = true;
};

const confirmRegistration = () => {
  showConfirmDialog.value = false;
  onFormSubmit(pendingFormValues.value);
};

const onFormSubmit = async (formValues) => {
  try {
    const requestValues = {
      email: formValues.email,
      password: formValues.password,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      state_id: formValues.state ? formValues.state.id : null,
      city_id: formValues.city ? formValues.city.id : null,
      address: formValues.address,
      postal_code: formValues.postalCode,
    }

    const response = await api.register(requestValues);

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Te enviamos un correo de confirmación.',
      life: 3000,
    });
    setTimeout(() => router.push('/verify-email'), 1500);
  }
  catch (err) {
    const errorData = err.response?.data
    if (errorData?.message && errorData.message.includes('email')) {
      errorMessage.value = 'El email ya está registrado en el sistema. Por favor usa un email diferente o contacta soporte si crees que es un error.';
      showErrorDialog.value = true;
    } else {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: errorData?.message || 'Error al registrar',
        life: 3000,
      });
    }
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