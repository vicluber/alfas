<template>
    <div class="d-flex flex-column justify-content-center align-items-center min-vh-100" v-if="!userStore.isLoggedIn">
      <div>
        <div class="text-center pb-5"><img src="@/assets/logo.png" alt="Logo" class="logo mb-3" width="150" /></div>
        <div class="container d-flex justify-content-center">
          <form @submit.prevent="login">
            <h1 class="h3 mb-3 fw-normal text-white">Please sign in</h1>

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

            <button class="w-100 btn btn-lg btn-primary border" type="submit">Sign in</button>

            <div class="mt-3">
              <router-link class="btn btn-secondary btn-lg w-100 border" to="/register">Register</router-link>
            </div>

            <p class="mt-5 mb-3 text-muted text-center">© 2017–2021</p>

            <div v-if="error" class="text-danger mt-3 text-center">{{ error }}</div>
          </form>
        </div>
      </div>
    </div>
  </template>
  
  <script setup>
  import { ref } from 'vue';
  import { useRouter } from 'vue-router';
  import InputText from 'primevue/inputtext';
  import api from '@/js/services/api';
  import { useUserStore } from '@/js/stores/user';
  
  const email = ref('');
  const password = ref('');
  const error = ref('');
  
  const router = useRouter();
  const userStore = useUserStore();
  
  const login = async () => {
    error.value = '';
    try {
      await api.login({ email: email.value, password: password.value });
      const userResponse = await api.getUser();
      userStore.setUser(userResponse.data.data);
      router.push('/')
    } catch (err) {
      error.value = err.response?.data?.message || 'Login failed';
    }
  };
  </script>
  