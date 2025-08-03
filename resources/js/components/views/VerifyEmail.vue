<template>
  <div class="d-flex justify-content-center align-items-center" style="height: 100vh;">
    <div class="text-center">
      <img :src="logo" alt="Logo" class="logo mb-4" />
      <h2>Revisa tu correo electrónico</h2>
      <p class="mt-3">Te enviamos un enlace de verificación. Haz clic en él para activar tu cuenta.</p>
      <router-link to="/login" class="btn btn-primary mt-4">Ir a iniciar sesión</router-link>
    </div>
  </div>
</template>

<script setup>
import logo from '@/assets/logo.png';
</script>

<style scoped>
.logo {
  width: 20%;
}
</style>
