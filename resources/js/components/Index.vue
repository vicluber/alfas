<template>
    <p v-if="loading">Loading...</p>
    <p v-else-if="!userStore.role">Your user is still being configured.</p>
  </template>
  
  <script setup>
  import { useUserStore } from '@/js/stores/user'
  import { onMounted, ref } from 'vue'
  import { useRouter } from 'vue-router'
  
  const userStore = useUserStore()
  const router = useRouter()
  const loading = ref(true)
  
  onMounted(() => {
    if (userStore.role === 'admin') {
      router.push('/admin')
    } else if (userStore.role === 'sales_agent') {
      router.push('/sales')
    } else {
      loading.value = false
    }
  })
  </script>
  