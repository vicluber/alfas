<template>
  <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
    <div>
      <div class="text-center py-5">
        <img :src="logo" alt="Logo" class="logo" />
        <h2 class="mt-3">Registro Negocio</h2>
      </div>
      <div>
        <BaseForm @submit="onSubmit" :initial-values="{ email }">
          <h3 class="mt-3">Datos de usuario</h3>
          <EmailField className="col-12" disabled />
          <div class="row">
            <PasswordField className="col-6" />
          </div>

          <h3 class="mt-4">Datos personales</h3>
          <div class="row">
            <FirstNameField className="col-6" />
            <LastNameField className="col-6" />
          </div>
          <AddressField className="col-12" />
          <TaxNumberField className="col-12" />
          <Location className="col-12" />

          <h3 class="mt-4">Datos del negocio</h3>
          <div class="row">
            <TextField name="business_name" label="Nombre del Negocio" className="col-12" />
          </div>
          <div class="row">
            <SelectField name="business_role" label="Tipo de Negocio" :options="roleOptions" className="col-12" />
          </div>
          <div class="row">
            <TextField name="business_location" label="Ubicación" className="col-12" />
          </div>
          <CheckboxField name="terms" className="col-12">
            Acepto los <a href="https://alfas.com.ar/terminos-y-condiciones.html" target="_blank">términos y condiciones</a>
          </CheckboxField>
          <div class="row">
            <Button type="submit" label="Registrar" class="mt-4 col-12" />
          </div>
        </BaseForm>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/js/services/api'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { Button } from 'primevue'
import {
  EmailField,
  PasswordField,
  FirstNameField,
  LastNameField,
  AddressField,
  TaxNumberField,
  Location,
  TextField,
  SelectField,
  CheckboxField,
} from '@/js/components/common/form-fields'
import { businessRoles } from '@/js/enums/businessRoles'
import logo from '@/assets/logo.png'

const roleOptions = Object.values(businessRoles)
const route = useRoute()
const router = useRouter()
const token = route.query.token || ''
const email = route.query.email || ''
const toast = useToast()

const onSubmit = async (formValues) => {
  try {
    await api.acceptInvitation({
      token,
      email,
      password: formValues.password,
      password_confirmation: formValues.password_confirmation,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      address: formValues.address,
      tax_number: String(formValues.taxNumber ?? ''),
      city_id: formValues.city?.id,
      state_id: formValues.state?.id,
      business_name: formValues.business_name,
      business_role: formValues.business_role?.value ?? formValues.business_role,
      business_location: formValues.business_location,
    })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Registro completado', life: 3000 })
    setTimeout(() => router.push('/login'), 1500)
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: err.response?.data?.message || 'Error al registrar', life: 3000 })
  }
}
</script>

<style scoped>
.logo {
  width: 20%;
}
</style>
