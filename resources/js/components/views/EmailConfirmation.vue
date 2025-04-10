<template>
    <div class="container mt-5 text-center">
        <h1 v-if="username">Welcome, {{ username }}!</h1>
        <p>You can now log in with your account.</p>
        <Login />
    </div>
</template>

<script setup>
import { useRoute } from 'vue-router';
import Login from './Login.vue';
const route = useRoute();
const username = route.query.name;
</script>