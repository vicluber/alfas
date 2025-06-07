<template>

    <div class="d-flex justify-content-center align-items-center h-100">
      <div>
        <div class="text-center py-5">
          <img
            :src="logo"
            alt="Logo"
            class="logo"
          />
        </div>
        <!-- Register Form -->
        <div>
          <div class="container d-flex flex-column justify-content-center">
            <form @submit.prevent="register">
              <div class="form-floating mb-3">
                <InputText v-model="username" type="text" class="form-control bg-white" id="floatingUsername"
                  placeholder="Nombre de usuario" />
                <label for="floatingUsername">Nombre de usuario</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="firstName" type="text" class="form-control bg-white" id="floatingFirstName"
                  placeholder="Nombre" />
                <label for="floatingFirstName">Nombre</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="lastName" type="text" class="form-control bg-white" id="floatingLastName"
                  placeholder="Apellido" />
                <label for="floatingLastName">Apellido</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="address" type="text" class="form-control bg-white" id="floatingAddress"
                  placeholder="Dirección" />
                <label for="floatingAddress">Dirección</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="taxNumber" type="text" class="form-control bg-white" id="floatingTaxNumber"
                  placeholder="Número de identificación fiscal" />
                <label for="floatingTaxNumber">Número de identificación fiscal</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="email" type="email" class="form-control bg-white" id="floatingInput"
                  placeholder="name@example.com" />
                <label for="floatingInput">Email address</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="password" type="password" class="form-control bg-white" id="floatingPassword"
                  placeholder="Password" />
                <label for="floatingPassword">Password</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="password_confirmation" type="password" class="form-control bg-white" id="floatingPasswordConfirm"
                  placeholder="Confirmar contraseña" />
                <label for="floatingPasswordConfirm">Confirmar contraseña</label>
              </div>

              <button class="w-100 btn btn-lg btn-primary fw-bolder" type="submit">Registrarse</button>
              
              <div v-if="error" class="text-danger mt-3 text-center">{{ error }}</div>
              <div v-if="success" class="text-success mt-3 text-center">{{ success }}</div>
            </form>
                                                <div class="mt-3">
                                                                <router-link to="/" class="btn btn-link text-white w-100 fw-bolder decoration-none" role="button">Atrás</router-link>
                                                        </div>
          </div>
        </div>
      </div>
    </div>
</template>

<script setup>
import { ref } from 'vue';
import axios from 'axios';
import { useRouter } from 'vue-router';
import InputText from 'primevue/inputtext';
import Password from 'primevue/password';
import Button from 'primevue/button';
import logo from '@/assets/logo.png';
const email = ref('');
const password = ref('');
const username = ref('');
const firstName = ref('');
const lastName = ref('');
const taxNumber = ref('');
const password_confirmation = ref('');
const address = ref('');
const error = ref('');
const success = ref('');
const router = useRouter();
const register = async () => {
  error.value = '';
  success.value = '';

  try {
    await axios.post('/api/register', {
      email: email.value,
      password: password.value,
      username: username.value,
      first_name: firstName.value,
      last_name: lastName.value,
      tax_number: taxNumber.value,
      password_confirmation: password_confirmation.value,
      address: address.value,
    });
    success.value = 'Registro exitoso. Redirigiendo...';
    setTimeout(() => {
      router.push('/login');
    }, 1500);
  } catch (err) {
    error.value = err.response?.data?.message || 'Error en el registro.';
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