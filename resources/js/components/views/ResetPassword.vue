<template>
  <div class="h-100">
    <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
      <div>
        <div class="text-center pb-3">
          <img :src="logo" alt="Logo" :class="['logo']" />
        </div>

        <div v-if="successMessage" class="alert alert-success text-center">
          {{ successMessage }}
          <div class="mt-3">
            <router-link to="/login" class="btn btn-primary">
              Ir al inicio de sesión
            </router-link>
          </div>
        </div>

        <div v-if="!successMessage">
          <div class="container">
            <div class="row justify-content-center">
              <div class="col-9">
                <form @submit.prevent="resetPassword">
                  <h1 class="h3 mb-3 fw-normal text-white">Restablecer contraseña</h1>
                  <p class="text-white mb-4">Ingresa tu nueva contraseña.</p>

                  <div class="form-floating mb-3">
                    <InputText
                      v-model="password"
                      type="password"
                      class="form-control bg-white"
                      id="floatingPassword"
                      placeholder="Nueva contraseña"
                      required
                    />
                    <label for="floatingPassword">Nueva contraseña</label>
                  </div>

                  <div class="form-floating mb-3">
                    <InputText
                      v-model="passwordConfirmation"
                      type="password"
                      class="form-control bg-white"
                      id="floatingPasswordConfirmation"
                      placeholder="Confirmar contraseña"
                      required
                    />
                    <label for="floatingPasswordConfirmation">Confirmar contraseña</label>
                  </div>

                  <button
                    class="w-100 btn btn-lg btn-primary fw-bolder"
                    type="submit"
                    :disabled="loading"
                  >
                    <span v-if="loading">Restableciendo...</span>
                    <span v-else>Restablecer contraseña</span>
                  </button>
                  <div
                    v-if="error"
                    class="text-danger mt-3 text-center"
                  >
                    {{ error }}
                  </div>
                </form>

                <div class="mt-3">
                  <router-link
                    to="/login"
                    class="btn btn-link text-white w-100 fw-bolder decoration-none"
                    role="button"
                  >
                    Volver al inicio de sesión
                  </router-link>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import InputText from 'primevue/inputtext';
import api from '@/js/services/api';
import logo from '@/assets/logo.png';
import { validatePassword, passwordRequirementsMessage } from '@/js/validations/password';

const password = ref('');
const passwordConfirmation = ref('');
const error = ref('');
const successMessage = ref('');
const loading = ref(false);

const router = useRouter();
const route = useRoute();

const token = ref('');
const email = ref('');

onMounted(() => {
  token.value = route.query.token || '';
  email.value = route.query.email || '';

  if (!token.value || !email.value) {
    error.value = 'Enlace de restablecimiento inválido o expirado';
  }
});

const resetPassword = async () => {
  error.value = '';

  if (!validatePassword(password.value)) {
    error.value = passwordRequirementsMessage;
    return;
  }

  if (password.value !== passwordConfirmation.value) {
    error.value = 'Las contraseñas no coinciden';
    return;
  }

  loading.value = true;

  try {
    const response = await api.resetPassword({
      email: email.value,
      token: token.value,
      password: password.value,
      password_confirmation: passwordConfirmation.value
    });
    successMessage.value = response.data.message;
  } catch (err) {
    error.value = err.response?.data?.message || 'Error al restablecer la contraseña';
  } finally {
    loading.value = false;
  }
};
</script>

<style scoped>
.form-control {
  color: #212529 !important;
}

.decoration-none {
  text-decoration: none !important;
}
</style>
