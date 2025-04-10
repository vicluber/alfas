<template>
  <TopNavbar v-if="userStore.isLoggedIn" />
  <router-view></router-view>
</template>

<script setup>
import TopNavbar from './components/common/TopNavbar.vue'
import { useUserStore } from '@/js/stores/user'
const userStore = useUserStore()
</script>

<style scoped></style>
