<template>
  <div style="height: 100vh;">
    <div class="d-flex flex-column h-100 align-items-center" :class="userStore.role ? `role-${userStore.role}` : 'bg-secondary'">
      <TopNavbar v-if="userStore.isLoggedIn" />
      <div class="flex-grow-1 d-flex align-items-center" :class="userStore.role ? `role-${userStore.role}` : 'bg-secondary'">
        <router-view v-slot="{ Component }">
          <transition :name="transitionName" mode="out-in">
            <component :is="Component" :key="$route.fullPath" />
          </transition>
        </router-view>
      </div>
    </div>
  </div>
  <Toast />
</template>

<script setup>
import TopNavbar from './components/common/TopNavbar.vue'
import { useUserStore } from '@/js/stores/user'
import { useRoute, useRouter } from 'vue-router'
import { ref } from 'vue'
import Toast from 'primevue/toast';

const userStore = useUserStore()
const router = useRouter()

// Track the current and previous route to determine navigation direction
const transitionName = ref('slide') // Default transition
let previousRoute = null

router.beforeEach((to, from, next) => {
  if (previousRoute && to.fullPath === previousRoute.fullPath) {
    // If navigating back, reverse the transition
    transitionName.value = 'slide-reverse'
  } else {
    // If navigating forward, use the default slide transition
    transitionName.value = 'slide'
  }
  previousRoute = from // Update the previous route
  next()
})
</script>

<style scoped>
.topNavbar {
  position: sticky;
  top: 0;
  z-index: 1000; /* Ensure it stays above other content */
}

/* Slide forward transition */
.slide-enter-active,
.slide-leave-active {
  transition: transform 0.4s ease;
  /* Smooth slide effect */
}

.slide-enter-from {
  transform: translateX(100%);
  /* Incoming component starts off-screen to the right */
}

.slide-enter-to {
  transform: translateX(0);
  /* Incoming component slides into its final position */
}

.slide-leave-from {
  transform: translateX(0);
  /* Outgoing component starts at its current position */
}

.slide-leave-to {
  transform: translateX(-100%);
  /* Outgoing component slides off-screen to the left */
}

/* Slide reverse transition (for back navigation) */
.slide-reverse-enter-active,
.slide-reverse-leave-active {
  transition: transform 0.4s ease;
  /* Smooth slide effect */
}

.slide-reverse-enter-from {
  transform: translateX(-100%);
  /* Incoming component starts off-screen to the left */
}

.slide-reverse-enter-to {
  transform: translateX(0);
  /* Incoming component slides into its final position */
}

.slide-reverse-leave-from {
  transform: translateX(0);
  /* Outgoing component starts at its current position */
}

.slide-reverse-leave-to {
  transform: translateX(100%);
  /* Outgoing component slides off-screen to the right */
}
</style>
