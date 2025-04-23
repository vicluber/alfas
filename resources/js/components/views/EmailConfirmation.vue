<template>
    <div class="d-flex flex-column justify-content-center align-items-center min-vh-100">
        <div>
            <div>
                <div class="text-center pb-5">
                    <img :src="logo" alt="Logo" :class="['logo mb-3', { 'logo-small': authMode !== 0 }]" />
                </div>
                <!-- Login Form -->
                <div>
                    <div class="container">
                        <div class="row justify-content-center">
                            <div class="col-9">
                                <h1 v-if="username">Welcome, {{ username }}!</h1>
                                <p>You can now log in with your account. But first you need a password for it.</p>
                                <form @submit.prevent="setPassword">
                                    <div class="form-group">
                                        <label for="password">New Password</label>
                                        <input type="password" v-model="password" class="form-control" required />
                                    </div>
                                    <div class="form-group">
                                        <label for="password_confirmation">Confirm Password</label>
                                        <input type="password" v-model="password_confirmation" class="form-control" required />
                                    </div>
                                    <button type="submit" class="btn btn-primary">Set Password</button>
                                </form>
                                <div class="mt-3">
                                    <button class="btn btn-link text-white w-100 fw-bolder decoration-none" @click="goBack">Atrás</button>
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
import { ref } from 'vue';
import axios from 'axios';
import { useRoute, useRouter } from 'vue-router';
import logo from '@/assets/logo.png';

const route = useRoute();
const router = useRouter();

const token = route.query.token;
const email = route.query.email;
const username = route.query.name || '';

const password = ref('');
const password_confirmation = ref('');

const setPassword = async () => {
    try {
        await axios.post('/api/reset-password', {
            email: email,
            token: token,
            password: password.value,
            password_confirmation: password_confirmation.value,
        });
        alert('Password set successfully! You can now log in.');
        router.push('/login');
    } catch (error) {
        alert('Failed to set password. Please try again.');
    }
};
</script>
<style scoped>
.decoration-none {
  text-decoration: none !important;
}
</style>