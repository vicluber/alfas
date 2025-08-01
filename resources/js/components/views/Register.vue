<template>

    <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
      <div>
        <div class="text-center py-5">
          <img :src="logo" alt="Logo" class="logo"/>
        </div>

        <div>
          <BaseForm @submit="onFormSubmit" autocomplete="off">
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
            <TaxNumberField className="col-12"/>
            <Location className="col-12"/>
            <CheckboxField name="terms" className="col-12">
              Acepto los <a href="https://alfas.com.ar/terminos-y-condiciones.html" target="_blank">términos y condiciones</a>
            </CheckboxField>
            <Button type="submit" label="Registrar" class="mt-4 col-12" />
          </BaseForm>
        </div>
      </div>
    </div>
</template>

<script setup>

import { useToast } from 'primevue/usetoast';
import { useRouter } from 'vue-router';
import api from '@/js/services/api';

import BaseForm from '../common/BaseForm.vue';
import { Button } from 'primevue';

import {
  Location, PasswordField,  FirstNameField,
  LastNameField, EmailField, TaxNumberField,
  CheckboxField,
} from '@/js/components/common/form-fields';

import logo from '@/assets/logo.png';

const toast = useToast();
const router = useRouter();

const onFormSubmit = async (formValues) => {
  try {
    const requestValues = {
      email: formValues.email,
      password: formValues.password,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      tax_number: formValues.taxNumber,
      state_id: formValues.state ? formValues.state.id : null,
      city_id: formValues.city ? formValues.city.id : null,
      address: formValues.address,
      postal_code: formValues.postal_code,
    }

    const response = await api.register(requestValues);

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Te enviamos un correo de confirmación.',
      life: 3000,
    });
    setTimeout(() => router.push({ path: '/login', query: { confirmation: '1' } }), 1500);
  }
  catch (err) {
    console.log(err)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al crear usuario: ' + err,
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