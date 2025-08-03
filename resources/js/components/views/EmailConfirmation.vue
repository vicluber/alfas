<template>
    <div>
        <div>
            <div>
                <div class="text-center pb-5">
                    <img :src="logo" alt="Logo" :class="['logo mb-3']" />
                </div>
                <!-- Login Form -->
                <div>
                    <div class="container">
                        <div class="row justify-content-center">
                            <div class="col-9">
                                <h1 v-if="username">¡Bienvenido/a, {{ username }}!</h1>
                                <p>Ahora puedes iniciar sesión con tu cuenta, pero primero necesitas establecer una contraseña.</p>
                                <form @submit.prevent="setPassword">
                                    <div class="form-group">
                                        <label for="password">Nueva Contraseña</label>
                                        <input type="password" v-model="password" class="form-control" required />
                                        <div v-if="errors.password" class="text-danger">{{ errors.password[0] }}</div>
                                    </div>
                                    <div class="form-group">
                                        <label for="password_confirmation">Confirmar Contraseña</label>
                                        <input type="password" v-model="password_confirmation" class="form-control" required />
                                        <div v-if="errors.password_confirmation" class="text-danger">{{ errors.password_confirmation[0] }}</div>
                                    </div>
                                    <button type="submit" class="btn btn-primary">Establecer Contraseña</button>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</template>

<script setup>
import { ref } from 'vue';
import axios from 'axios';
import { useRoute, useRouter } from 'vue-router';
import { validatePassword, passwordRequirementsMessage } from '@/js/validations/password';
import logo from '@/assets/logo.png';

const route = useRoute();
const router = useRouter();

const token = route.query.token;
const email = route.query.email;
const username = route.query.name || '';

const password = ref('');
const password_confirmation = ref('');
const errors = ref({});

const setPassword = async () => {
    errors.value = {};
    if (!validatePassword(password.value)) {
        errors.value.password = [passwordRequirementsMessage];
    }
    if (password.value !== password_confirmation.value) {
        errors.value.password_confirmation = ['Las contraseñas no coinciden'];
    }
    if (Object.keys(errors.value).length > 0) {
        return;
    }
    try {
        await axios.post('/api/reset-password', {
            email: email,
            token: token,
            password: password.value,
            password_confirmation: password_confirmation.value,
        });
        errors.value = {};
        alert('¡Contraseña establecida con éxito! Ahora puedes iniciar sesión.');
        router.push('/login');
    } catch (error) {
        errors.value = error.response?.data?.errors || {};
        const message =
            errors.value.password?.[0] ||
            error.response?.data?.message ||
            'No se pudo establecer la contraseña. Por favor, intenta de nuevo.';
        alert(message);
    }
};
</script>
<style scoped>
.decoration-none {
  text-decoration: none !important;
}
</style>