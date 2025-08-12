<template>
  <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
    <div>
      <div class="text-center py-5">
        <img :src="logo" alt="Logo" class="logo" />
        <h2 class="mt-3">Aceptar Invitación</h2>
      </div>
      <div>
        <BaseForm
          ref="formRef"
          @submit="showConfirmationDialog"
          autocomplete="off"
          :initial-values="{ email }"
          :reset-on-submit="false"
        >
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
          <Location className="col-12" />
          <Button type="submit" label="Aceptar" class="mt-4 col-12" />
        </BaseForm>
      </div>
    </div>
    <Dialog v-model:visible="showConfirmDialog" modal header="Confirmar Registro" :style="{ width: '450px' }">
      <p>¿Continuar? Algunos datos no pueden editarse. Verifique la información cuidadosamente antes de registrarse.</p>
      <template #footer>
        <Button label="Cancelar" @click="showConfirmDialog = false" severity="secondary" />
        <Button label="Confirmar" @click="confirmRegistration" />
      </template>
    </Dialog>
  </div>
</template>

<script setup>
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/js/services/api'

import BaseForm from '../common/BaseForm.vue'
import { Button, Dialog } from 'primevue'
import { ref } from 'vue'

import {
  EmailField,
  PasswordField,
  FirstNameField,
  LastNameField,
  Location,
} from '@/js/components/common/form-fields'

import logo from '@/assets/logo.png'

const route = useRoute()
const router = useRouter()

const token = route.query.token || ''
const email = route.query.email || ''

const toast = useToast()
const showConfirmDialog = ref(false)
const pendingFormValues = ref(null)
const formRef = ref(null)

const showConfirmationDialog = (formValues) => {
  pendingFormValues.value = formValues
  showConfirmDialog.value = true
}

const confirmRegistration = () => {
  showConfirmDialog.value = false
  onFormSubmit(pendingFormValues.value)
}

const onFormSubmit = async (formValues) => {
  try {
    await api.acceptPlanInvitation({
      token,
      email,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      address: formValues.address,
      postal_code: formValues.postalCode,
      city_id: formValues.city?.id,
      state_id: formValues.state?.id,
      password: formValues.password,
      password_confirmation: formValues.password_confirmation,
    })

    formRef.value?.resetForm()

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Plan activado. Te enviamos un correo de confirmación.',
      life: 3000,
    })
    setTimeout(() => router.push('/verify-email'), 1500)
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
