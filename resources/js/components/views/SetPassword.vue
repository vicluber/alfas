<template>
    <div class="container mt-5">
        <h1>Establecer Contraseña</h1>
        <form @submit.prevent="setPassword">
            <div class="form-group">
                <label for="password">Nueva Contraseña</label>
                <input type="password" v-model="password" class="form-control" required />
            </div>
            <div class="form-group">
                <label for="password_confirmation">Confirmar Contraseña</label>
                <input type="password" v-model="password_confirmation" class="form-control" required />
            </div>
            <button type="submit" class="btn btn-primary">Establecer Contraseña</button>
        </form>
    </div>
</template>

<script setup>
import { ref } from 'vue';
import axios from 'axios';
import { useRoute, useRouter } from 'vue-router';

const route = useRoute();
const router = useRouter();
const userId = route.query.user_id;

const password = ref('');
const password_confirmation = ref('');

const setPassword = async () => {
    try {
        await axios.post('/api/set-password', {
            user_id: userId,
            password: password.value,
            password_confirmation: password_confirmation.value,
        });
        alert('¡Contraseña establecida con éxito! Ahora puedes iniciar sesión.');
        router.push('/login');
    } catch (error) {
        alert('No se pudo establecer la contraseña. Por favor, intenta de nuevo.');
    }
};
</script>