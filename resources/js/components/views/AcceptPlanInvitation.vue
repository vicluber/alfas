<template>
  <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
    <div>
      <div class="text-center py-5">
        <img :src="logo" alt="Logo" class="logo" />
        <h2 class="mt-3">Aceptar Invitación</h2>
      </div>
      <div>
        <BaseForm @submit="onFormSubmit" autocomplete="off" :initial-values="{ email }">
          <TextField name="username" label="Usuario" />
          <EmailField className="col-12" disabled />
          <div class="row">
            <PasswordField className="col-6" />
          </div>
          <div class="row">
            <FirstNameField className="col-6" />
            <LastNameField className="col-6" />
          </div>
          <AddressField className="col-12" />
          <TaxNumberField className="col-12" />
          <Button type="submit" label="Aceptar" class="mt-4 col-12" />
        </BaseForm>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/js/services/api'

import BaseForm from '../common/BaseForm.vue'
import { Button } from 'primevue'

import {
  TextField,
  EmailField,
  PasswordField,
  FirstNameField,
  LastNameField,
  AddressField,
  TaxNumberField,
} from '@/js/components/common/form-fields'

import logo from '@/assets/logo.png'

const route = useRoute()
const router = useRouter()

const token = route.query.token || ''
const email = route.query.email || ''

const toast = useToast()

const onFormSubmit = async (formValues) => {
  try {
    await api.acceptPlanInvitation({
      token,
      email,
      username: formValues.username,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      address: formValues.address,
      tax_number: String(formValues.taxNumber ?? ''),
      password: formValues.password,
      password_confirmation: formValues.password_confirmation,
    })

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Plan activado. Te enviamos un correo de confirmación.',
      life: 3000,
    })
    setTimeout(() => router.push({ path: '/login', query: { confirmation: '1' } }), 1500)
  } catch (err) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: err.response?.data?.message || 'Error al activar el plan.',
      life: 3000,
    })
  }
}
</script>

<style scoped>
.logo {
  width: 20%;
}
.form-control {
  color: #212529 !important;
}
</style>
