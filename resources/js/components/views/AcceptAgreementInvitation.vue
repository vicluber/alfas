<template>
  <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
    <div>
      <div class="text-center py-5">
        <img :src="logo" alt="Logo" class="logo" />
        <h2 class="mt-3">Aceptar Convenio de Alojamiento</h2>
        <p class="text-muted">Complete los datos para crear su negocio y aceptar el convenio</p>
      </div>
      <div>
        <BaseForm @submit="showConfirmationDialog" :initial-values="{ email }" :reset-on-submit="false">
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

          <hr>
          <h3 class="mt-4">Datos del alojamiento</h3>
          <div class="row">
            <TextField name="businessName" label="Nombre del alojamiento" className="col-12" />
          </div>
          <div class="row">
            <TaxNumberField className="col-12"/>
          </div>

          <CheckboxField name="terms" className="col-12">
            Acepto los <a href="https://alfas.com.ar/terminos-y-condiciones.html" target="_blank">términos y condiciones</a>
          </CheckboxField>
          <div class="row">
            <Button type="submit" label="Aceptar Convenio" class="mt-4 col-12" />
          </div>
        </BaseForm>
      </div>
    </div>

    <Dialog v-model:visible="showConfirmDialog" modal header="Confirmar Aceptación" :style="{ width: '450px' }">
      <p>¿Confirma la aceptación del convenio? Una vez aceptado, se creará su negocio y cuenta de usuario.</p>
      <template #footer>
        <Button label="Cancelar" @click="showConfirmDialog = false" severity="secondary" />
        <Button label="Confirmar" @click="confirmAcceptance" />
      </template>
    </Dialog>

    <!-- Error Dialog -->
    <Dialog v-model:visible="showErrorDialog" modal :closable="false" :header="errorTitle" :style="{ width: '450px' }">
      <p>{{ errorMessage }}</p>
      <template #footer>
        <Button label="Cerrar" @click="showErrorDialog = false" />
      </template>
    </Dialog>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'
import api from '@/js/services/api'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { Button, Dialog } from 'primevue'
import {
  EmailField,
  PasswordField,
  FirstNameField,
  LastNameField,
  Location,
  CheckboxField,
  TextField,
  TaxNumberField,
} from '@/js/components/common/form-fields'
import logo from '@/assets/logo.png'

const route = useRoute()
const router = useRouter()
const token = route.query.token || ''
const email = route.query.email || ''
const toast = useToast()
const showErrorDialog = ref(false)
const errorMessage = ref('')
const errorTitle = ref('')
const showConfirmDialog = ref(false)
const pendingFormValues = ref(null)

const showConfirmationDialog = (formValues) => {
  pendingFormValues.value = formValues
  showConfirmDialog.value = true
}

const confirmAcceptance = () => {
  showConfirmDialog.value = false
  onSubmit(pendingFormValues.value)
}

const onSubmit = async (formValues) => {
  try {
    await api.acceptAgreementInvitation({
      token,
      email,
      password: formValues.password,
      password_confirmation: formValues.password_confirmation,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      address: formValues.address,
      postal_code: formValues.postalCode,
      city_id: formValues.city?.id,
      state_id: formValues.state?.id,
      business_name: formValues.businessName,
      tax_number: formValues.taxNumber,
    })
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Convenio aceptado y negocio creado exitosamente', 
      life: 3000 
    })
    setTimeout(() => router.push('/verify-email'), 1500)
  } catch (err) {
    const errorData = err.response?.data
    if (errorData?.error_type === 'duplicate_email') {
      errorTitle.value = 'Ya está registrado'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else if (errorData?.error_type === 'invalid_token') {
      errorTitle.value = 'Token inválido'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else if (errorData?.error_type === 'already_accepted') {
      errorTitle.value = 'Convenio ya aceptado'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else {
      toast.add({ 
        severity: 'error', 
        summary: 'Error', 
        detail: errorData?.message || 'Error al aceptar convenio', 
        life: 3000 
      })
    }
  }
}
</script>

<style scoped>
.logo {
  width: 20%;
}
</style>