<template>
  <TopNavbar v-if="userStore.isLoggedIn" />
  <router-view></router-view>
</template>

<script setup>
import TopNavbar from './components/common/TopNavbar.vue'
import { useUserStore } from '@/js/stores/user'
import { onMounted, onBeforeUnmount } from 'vue'
import { useRouter } from 'vue-router'

const userStore = useUserStore()
const router = useRouter()

function handlePopState(event) {
  alert('Botón atrás interceptado')

  // Volvemos a inflar el historial para que no se cierre la app
  window.history.pushState(null, '', window.location.href)

  // Y navegamos atrás en el historial de Vue
  router.back()
}

onMounted(() => {
  // Inflamos la historia inicial para prevenir que el back cierre la app
  window.history.pushState(null, '', window.location.href)

  // Interceptamos el botón atrás
  window.addEventListener('popstate', handlePopState)
})

onBeforeUnmount(() => {
  window.removeEventListener('popstate', handlePopState)
})
</script>

<style scoped></style>
