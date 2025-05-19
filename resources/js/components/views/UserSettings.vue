<template>
  <div class="user-settings-container container py-5">
    <h2 class="mb-4">Configuración de usuario</h2>

    <!-- Display user data -->
    <div class="mb-4">
      <p><strong>Nombre de usuario:</strong> {{ user.data.username }}</p>
      <p><strong>Email:</strong> {{ user.data.email }}</p>
    </div>

    <!-- Password reset form -->
    <div class="card p-4">
      <h5 class="mb-3">Cambiar contraseña</h5>
      <div class="form-floating mb-3">
        <input type="password" class="form-control" id="currentPassword" placeholder="Contraseña actual" />
        <label for="currentPassword">Contraseña actual</label>
      </div>
      <div class="form-floating mb-3">
        <input type="password" class="form-control" id="newPassword" placeholder="Nueva contraseña" />
        <label for="newPassword">Nueva contraseña</label>
      </div>
      <button class="btn btn-primary w-100">Actualizar contraseña</button>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
 import api from '../../services/api';

const user = ref({ username: '', email: '' });

const getUser = async () => {
  try {
    const response = await api.getUser(); 
    user.value = response.data;   
    
  } catch (error) {
    console.error('Failed to fetch user info:', error);
  }
};

onMounted(() => {
  getUser();
});
</script>



