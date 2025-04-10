<template>
  <div class="container">
    <img src="@/assets/logo.png" alt="Logo" class="logo" width="150" />
    <p>Por favor ingresa tus datos</p>

    <InputText v-model="username" placeholder="Username.." class="input-field" />
    <InputText v-model="firstName" placeholder="First name.." class="input-field" />
    <InputText v-model="lastName" placeholder="Last name.." class="input-field" />
    <InputText v-model="address" placeholder="Address.." class="input-field" />
    <InputText v-model="taxNumber" placeholder="Tax number.." class="input-field" />
    <InputText v-model="email" placeholder="Ingresa tu email.." class="input-field" />
    <Password v-model="password" placeholder="Ingresa tu contraseña.." class="input-field" />
    <Password v-model="password_confirmation" placeholder="Repite tu contraseña.." class="input-field" />

    <Button label="Registrarse" class="login-btn" @click="register" />

    <p v-if="error" class="error">{{ error }}</p>
    <p v-if="success" class="success">{{ success }}</p>
  </div>
</template>

<script setup>
import { ref } from 'vue';
import axios from 'axios';
import { useRouter } from 'vue-router';
import InputText from 'primevue/inputtext';
import Password from 'primevue/password';
import Button from 'primevue/button';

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
    const response = await axios.post('/api/register', {
      email: email.value,
      password: password.value,
      username: username.value,
      first_name: firstName.value,
      last_name: lastName.value,
      tax_number: taxNumber.value,
      password_confirmation: password_confirmation.value,
      address: address.value,
    });
    setTimeout(() => {
      router.push('/login');
    }, 1500);
  } catch (err) {
    error.value = err.response?.data?.message || 'Error en el registro.';
  }
};
</script>
