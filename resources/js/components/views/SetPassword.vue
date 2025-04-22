<template>
    <div class="container mt-5">
        <h1>Set Your Password</h1>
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
        alert('Password set successfully! You can now log in.');
        router.push('/login');
    } catch (error) {
        alert('Failed to set password. Please try again.');
    }
};
</script>