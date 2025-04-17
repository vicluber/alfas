<template>
    <p v-if="loading">Loading...</p>
    <p v-else-if="!userStore.role">Your user is still being configured.</p>
  </template>
  
  <script setup>
  import { useUserStore } from '@/js/stores/user'
  import { onMounted, ref } from 'vue'
  import { useRouter } from 'vue-router'

  import { roles } from '@/js/enums/roles.js'
  
  const userStore = useUserStore()
  const router = useRouter()
  const loading = ref(true)
  
  onMounted(() => {
    if (userStore.role === roles.admin.value) {
      router.push('/admin')
    } else if (userStore.role === roles.agency.value) {
      router.push('/sales')
    } else if (userStore.role === roles.host_user.value) {
      router.push('/host')
    } else if (userStore.role === roles.business_user.value) {
      router.push('/business')
    } else {
      loading.value = false
    }
  })
  </script>
  