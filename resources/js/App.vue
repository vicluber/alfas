<template>
  <TopNavbar v-if="userStore.isLoggedIn" />

  <!-- Dynamically set the transition name based on navigation direction -->
  <transition :name="transitionName" mode="out-in">
    <router-view :key="$route.fullPath" />
  </transition>
</template>

<script setup>
import TopNavbar from './components/common/TopNavbar.vue'
import { useUserStore } from '@/js/stores/user'
import { useRoute, useRouter } from 'vue-router'
import { ref, onMounted, onUnmounted } from 'vue'

const userStore = useUserStore()
const route = useRoute()
const router = useRouter()

// Track the current and previous route to determine navigation direction
const transitionName = ref('slide') // Default transition
let previousRoute = null

router.beforeEach((to, from, next) => {
  if (previousRoute && to.fullPath === previousRoute.fullPath) {
    transitionName.value = 'slide-reverse'
  } else {
    transitionName.value = 'slide'
  }
  previousRoute = from
  next()
})

// 🛠 NEW: Adjust app height dynamically
const adjustAppHeight = () => {
  const app = document.getElementById('app')
  if (app) {
    app.style.height = `${window.innerHeight}px`
  }
}

onMounted(() => {
  window.addEventListener('resize', adjustAppHeight)
  adjustAppHeight() // call once immediately
})

onUnmounted(() => {
  window.removeEventListener('resize', adjustAppHeight)
})
</script>


<style scoped>
/* Slide forward transition */
.slide-enter-active,
.slide-leave-active {
  transition: transform 0.4s ease; /* Smooth slide effect */
}

.slide-enter-from {
  transform: translateX(100%); /* Incoming component starts off-screen to the right */
}

.slide-enter-to {
  transform: translateX(0); /* Incoming component slides into its final position */
}

.slide-leave-from {
  transform: translateX(0); /* Outgoing component starts at its current position */
}

.slide-leave-to {
  transform: translateX(-100%); /* Outgoing component slides off-screen to the left */
}

/* Slide reverse transition (for back navigation) */
.slide-reverse-enter-active,
.slide-reverse-leave-active {
  transition: transform 0.4s ease; /* Smooth slide effect */
}

.slide-reverse-enter-from {
  transform: translateX(-100%); /* Incoming component starts off-screen to the left */
}

.slide-reverse-enter-to {
  transform: translateX(0); /* Incoming component slides into its final position */
}

.slide-reverse-leave-from {
  transform: translateX(0); /* Outgoing component starts at its current position */
}

.slide-reverse-leave-to {
  transform: translateX(100%); /* Outgoing component slides off-screen to the right */
}
</style>
