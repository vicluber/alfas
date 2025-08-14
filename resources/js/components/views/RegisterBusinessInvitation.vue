<template>
  <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
    <div>
      <div class="text-center py-5">
        <img :src="logo" alt="Logo" class="logo" />
        <h2 class="mt-3">Registro Negocio</h2>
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

          <h3 class="mt-4">Datos del negocio</h3>
          <Location className="col-12" />
          <div class="row">
            <TextField name="business_name" label="Nombre del Negocio" className="col-12" />
          </div>
          <div class="row">
            <TaxNumberField className="col-12" />
          </div>
          <div class="row">
            <SelectField name="business_role" label="Tipo de Negocio" :options="roleOptions" className="col-12" />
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

    <Dialog v-model:visible="showConfirmDialog" modal header="Confirmar Registro" :style="{ width: '450px' }">
      <p>¿Continuar? Algunos datos son permanentes. Verifique la información cuidadosamente antes de registrarse.</p>
      <template #footer>
        <Button label="Cancelar" @click="showConfirmDialog = false" severity="secondary" />
        <Button label="Confirmar" @click="confirmRegistration" />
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
  TextField,
  TaxNumberField,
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
const showErrorDialog = ref(false)
const errorMessage = ref('')
const errorTitle = ref('')
const showConfirmDialog = ref(false)
const pendingFormValues = ref(null)

const showConfirmationDialog = (formValues) => {
  pendingFormValues.value = formValues
  showConfirmDialog.value = true
}

const confirmRegistration = () => {
  showConfirmDialog.value = false
  onSubmit(pendingFormValues.value)
}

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
      postal_code: formValues.postalCode,
      city_id: formValues.city?.id,
      state_id: formValues.state?.id,
      business_name: formValues.business_name,
      tax_number: formValues.taxNumber,
      business_role: formValues.business_role?.value ?? formValues.business_role,
    })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Registro completado', life: 3000 })
    setTimeout(() => router.push('/verify-email'), 1500)
  } catch (err) {
    const errorData = err.response?.data
    if (errorData?.error_type === 'duplicate_email') {
      errorTitle.value = 'Ya está registrado'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else if (errorData?.error_type === 'invitation_used') {
      errorTitle.value = 'Invitación ya utilizada'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else if (errorData?.error_type === 'invalid_invitation') {
      errorTitle.value = 'Invitación inválida'
      errorMessage.value = errorData.error
      showErrorDialog.value = true
    } else {
      toast.add({ severity: 'error', summary: 'Error', detail: errorData?.message || 'Error al registrar', life: 3000 })
    }
  }
}
</script>

<style scoped>
.logo {
  width: 20%;
}
</style>
