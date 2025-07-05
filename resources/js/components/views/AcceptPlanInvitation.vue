<template>
  <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
    <div class="container col-8">
      <h2 class="mb-4">Aceptar Invitación</h2>
      <form @submit.prevent="submit">
        <div class="form-floating mb-3">
          <InputText v-model="username" class="form-control bg-white" id="floatingUsername" placeholder="Usuario" />
          <label for="floatingUsername">Usuario</label>
        </div>
        <div class="form-floating mb-3">
          <InputText v-model="firstName" class="form-control bg-white" id="floatingFirstName" placeholder="Nombre" />
          <label for="floatingFirstName">Nombre</label>
        </div>
        <div class="form-floating mb-3">
          <InputText v-model="lastName" class="form-control bg-white" id="floatingLastName" placeholder="Apellido" />
          <label for="floatingLastName">Apellido</label>
        </div>
        <div class="form-floating mb-3">
          <InputText v-model="address" class="form-control bg-white" id="floatingAddress" placeholder="Dirección" />
          <label for="floatingAddress">Dirección</label>
        </div>
        <div class="form-floating mb-3">
          <InputText v-model="taxNumber" class="form-control bg-white" id="floatingTaxNumber" placeholder="Número de identificación fiscal" />
          <label for="floatingTaxNumber">Número de identificación fiscal</label>
        </div>
        <div class="form-floating mb-3">
          <InputText :modelValue="email" disabled class="form-control bg-white" id="floatingEmail" />
          <label for="floatingEmail">Correo electrónico</label>
        </div>
        <div class="form-floating mb-3">
          <InputText v-model="password" type="password" class="form-control bg-white" id="floatingPassword" placeholder="Contraseña" />
          <label for="floatingPassword">Contraseña</label>
        </div>
        <div class="form-floating mb-3">
          <InputText v-model="password_confirmation" type="password" class="form-control bg-white" id="floatingPasswordConfirm" placeholder="Confirmar contraseña" />
          <label for="floatingPasswordConfirm">Confirmar contraseña</label>
        </div>
        <button class="w-100 btn btn-lg btn-primary fw-bolder" type="submit">Aceptar</button>
        <div v-if="error" class="text-danger mt-3 text-center">{{ error }}</div>
        <div v-if="success" class="text-success mt-3 text-center">{{ success }}</div>
      </form>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import InputText from 'primevue/inputtext'
import api from '@/js/services/api'

const route = useRoute()
const router = useRouter()

const token = route.query.token || ''
const email = route.query.email || ''

const username = ref('')
const firstName = ref('')
const lastName = ref('')
const address = ref('')
const taxNumber = ref('')
const password = ref('')
const password_confirmation = ref('')
const error = ref('')
const success = ref('')

const submit = async () => {
  error.value = ''
  success.value = ''
  try {
    await api.acceptPlanInvitation({
      token,
      email,
      username: username.value,
      first_name: firstName.value,
      last_name: lastName.value,
      address: address.value,
      tax_number: taxNumber.value,
      password: password.value,
      password_confirmation: password_confirmation.value
    })
    success.value = 'Plan activado. Redirigiendo...'
    setTimeout(() => router.push('/login'), 1500)
  } catch (err) {
    error.value = err.response?.data?.message || 'Error al activar el plan.'
  }
}
</script>

<style scoped>
.form-control {
  color: #212529 !important;
}
</style>
