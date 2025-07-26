<template>
  <header class="navbar navbar-dark sticky-top bg-primary flex-md-nowrap p-0 shadow w-100 topNavbar p-3 bg-primary">
    <div class="col-md-3 col-lg-2" to="/">
      <img src="@/assets/logo.png" alt="Logo" class="me-3" width="40" />
    </div>
    
    <div class="navbar-nav">
      <div class="d-flex flex-row">
        <router-link class="nav-link px-3" to="/" custom v-slot="{ navigate }">
          <i class="pi pi-home text-white" @click="navigate" style="font-size: 1.5rem;"></i>
        </router-link>
        <router-link class="nav-link px-3" :to="settingsPath" custom v-slot="{ navigate }">
          <i class="pi pi-user text-white" @click="navigate" style="font-size: 1.5rem;"></i>
        </router-link>
        <a class="nav-link px-3" v-if="userStore.isLoggedIn" href="#" @click.prevent="logout">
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
import { computed } from 'vue';

const router = useRouter();
const userStore = useUserStore();

const settingsPath = computed(() => {
  switch (userStore.role) {
    case 'admin':
      return '/admin/user-settings';
    case 'agency_user':
      return '/sales/user-settings';
    case 'host_user':
      return '/host/user-settings';
    case 'business_user':
      return '/business/user-settings';
    case 'tourist':
      return '/tourist/user-settings';
    case 'external_user':
      return '/external/user-settings';
    default:
      return '/user-settings';
  }
});

const logout = async () => {
  try {
    await api.logout();
  } catch (error) {
    console.log(error);
  } finally {
    userStore.clearUser();
    document.cookie = "laravel_session=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/;";
    router.push('/login');
  }
};

</script>