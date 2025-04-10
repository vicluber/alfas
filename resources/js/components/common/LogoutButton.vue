<!-- resources/js/components/LogoutButton.vue -->
<template>
    <button @click="logout">Logout</button>
</template>

<script setup>
import axios from 'axios';

const logout = async () => {
    try {
        await axios.post('/logout', {}, {
            headers: { Authorization: `Bearer ${localStorage.getItem('token')}` }
        });
        localStorage.removeItem('token');
        window.location.href = '/login'; // Redirect user to login page
    } catch (error) {
        console.error("Logout failed:", error);
    }
};
</script>
