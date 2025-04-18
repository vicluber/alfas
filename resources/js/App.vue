
<template>
  <TopNavbar v-if="userStore.isLoggedIn" />
  <transition name="fade" mode="out-in">
    <router-view />
  </transition>
</template>

<script setup>
import TopNavbar from './components/common/TopNavbar.vue'
import { useUserStore } from '@/js/stores/user'
import { onMounted, onBeforeUnmount } from 'vue'
import { useRouter } from 'vue-router'

const userStore = useUserStore()
const router = useRouter()

</script>

<style scoped>
/* Example fade transition */
.fade-enter-active, .fade-leave-active {
  transition: opacity 0.4s;
}
.fade-enter-from, .fade-leave-to {
  opacity: 0;
}
</style>
