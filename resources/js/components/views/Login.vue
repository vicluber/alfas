<template>
  <div class="d-flex flex-column justify-content-center align-items-center min-vh-100" v-if="!userStore.isLoggedIn">
    <div>
      

      <!-- Wrap all modes inside a transition block -->
      <transition name="fade" mode="out-in">
        <div :key="authMode">
          <div class="text-center pb-5">
            <img
              :src="logo"
              alt="Logo"
              :class="['logo mb-3', { 'logo-small': authMode !== 0 }]"
            />
          </div>
          <!-- Initial options -->
          <div v-if="authMode === 0" class="row mx-4">
            <div class="col-6">
              <button class="btn btn-primary w-100 fw-bolder" @click="showLogin">Ingresar</button>
            </div>
            <div class="col-6">
              <button class="btn btn-primary w-100 fw-bolder" @click="showRegister">Registrarse</button>
            </div>
            <div class="col-12 text-center mt-3">
              <a href="#" class="text-light">Leer términos y condiciones</a>
            </div>
          </div>

          <!-- Login Form -->
          <div v-else-if="authMode === 1">
            <div class="container d-flex justify-content-center">
              <form @submit.prevent="login">
                <h1 class="h3 mb-3 fw-normal text-white">Bienvenido de nuevo!</h1>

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

                <div class="checkbox mb-3">
                  <label class="text-white">
                    <input type="checkbox" value="remember-me" /> Remember me
                  </label>
                </div>

                <button class="w-100 btn btn-lg btn-primary fw-bolder" type="submit">Sign in</button>

                <div class="mt-3">
                  <button class="btn btn-link text-white w-100 fw-bolder text-primary" @click="showWelcome">Atrás</button>
                </div>

                <p class="text-muted text-center">© 2017–2021</p>
                <div v-if="error" class="text-danger mt-3 text-center">{{ error }}</div>
              </form>
            </div>
          </div>

          <!-- Register Form -->
          <div v-else-if="authMode === 2" class="container d-flex justify-content-center">
            <form @submit.prevent="register">
              <h1 class="h3 mb-3 fw-normal text-white">Create a new account</h1>

              <div class="form-floating mb-3">
                <InputText v-model="email" type="email" class="form-control bg-white" id="registerEmail"
                  placeholder="name@example.com" />
                <label for="registerEmail">Email address</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="password" type="password" class="form-control bg-white" id="registerPassword"
                  placeholder="Password" />
                <label for="registerPassword">Password</label>
              </div>

              <div class="form-floating mb-3">
                <InputText v-model="confirmPassword" type="password" class="form-control bg-white"
                  id="confirmPassword" placeholder="Confirm Password" />
                <label for="confirmPassword">Confirm Password</label>
              </div>

              <button class="w-100 btn btn-lg btn-success border" type="submit">Register</button>

              <div class="mt-3">
                <button class="btn btn-link text-white w-100 border" @click="showWelcome">← Back</button>
              </div>

              <div v-if="error" class="text-danger mt-3 text-center">{{ error }}</div>
            </form>
          </div>
        </div>
      </transition>
    </div>
  </div>
</template>

  
<script setup>
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import InputText from 'primevue/inputtext';
import api from '@/js/services/api';
import { useUserStore } from '@/js/stores/user';
import logo from '@/assets/logo.png';
const email = ref('');
const password = ref('');
const confirmPassword = ref('');
const error = ref('');

const router = useRouter();
const userStore = useUserStore();

const authMode = ref(0);

const showLogin = () => {
  authMode.value = 1;
};

const showRegister = () => {
  authMode.value = 2;
};

const showWelcome = () => {
  authMode.value = 0;
};

const login = async () => {
  error.value = '';
  try {
    await api.login({ email: email.value, password: password.value });
    const userResponse = await api.getUser();
    userStore.setUser(userResponse.data.data);
    router.push('/');
  } catch (err) {
    error.value = err.response?.data?.message || 'Login failed';
  }
};

const register = () => {
  error.value = '';
  if (password.value !== confirmPassword.value) {
    error.value = 'Passwords do not match';
    return;
  }
};
</script>

<style scoped>
.logo {
  width: 65%;
  transition: width 0.3s ease;
}

.logo-small {
  width: 35%;
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.3s ease;
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
