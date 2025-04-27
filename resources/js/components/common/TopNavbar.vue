<template>
  <header class="navbar navbar-dark sticky-top bg-primary flex-md-nowrap p-0 shadow">
    <div class="col-md-3 col-lg-2 me-0 p-4" to="/">
      <img src="@/assets/logo.png" alt="Logo" class="logo me-3" width="40" />
    </div>
    
    <div class="navbar-nav">
      <div class="d-flex flex-row">
        <a class="nav-link px-3" href="#">
          <i class="pi pi-user" style="font-size: 1.5rem"></i>
        </a>
        <a class="nav-link px-3" v-if="userStore.isLoggedIn" href="#" @click="logout">
          <i class="pi pi-sign-out text-white" style="font-size: 1.5rem"></i>
        </a>
      </div>
    </div>
  </header>
</template>

<script setup>
import { useRouter } from 'vue-router';
import api from '@/js/services/api';
import { useUserStore } from '@/js/stores/user';

const router = useRouter();
const userStore = useUserStore();

const logout = async () => {
  try {
    await api.logout();
    userStore.clearUser();
    document.cookie = "laravel_session=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/;";
    router.push('/login');
  } catch (error) {
    console.log(error);
  }
};

</script>