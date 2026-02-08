<template>
  <div class="app-container" :class="randomBackgroundClass">
    <div v-if="loadingStore.loading" class="spinner-overlay">
      <ProgressSpinner />
    </div>
    <TopNavbar v-if="userStore.isLoggedIn" />
    <div class="app-sections d-flex flex-column align-items-center justify-content-center">
      <div :class="userStore.role ? `w-100` : ''">
          <div class="router-container">
            <router-view v-slot="{ Component }">
              <transition :name="transitionName" mode="out-in">
                <component :is="Component" :key="$route.fullPath" />
              </transition>
            </router-view>
          </div>
      </div>
    </div>
  </div>
  <Toast />
  <ConfirmDialog />
</template>

<script setup>
import TopNavbar from './components/common/TopNavbar.vue'
import { useUserStore } from '@/js/stores/user'
import { useInvoiceStore } from '@/js/stores/invoice'
import { useAgreementStore } from '@/js/stores/agreement'
import { useLoadingStore } from '@/js/stores/useLoadingStore'
import { useCityStore } from '@/js/stores/city';
import { useStateStore } from '@/js/stores/state';
import { ProgressSpinner } from 'primevue';
import { useRouter } from 'vue-router'
import { ref } from 'vue'
import Toast from 'primevue/toast';
import ConfirmDialog from 'primevue/confirmdialog';
import { computed } from 'vue'

const userStore = useUserStore()

// Random background selector
const backgroundPatterns = ['bg-pattern-1', 'bg-pattern-2', 'bg-pattern-3', 'bg-pattern-4', 'bg-pattern-5']
const randomBackgroundClass = computed(() => {
  const randomIndex = Math.floor(Math.random() * backgroundPatterns.length)
  return backgroundPatterns[randomIndex]
})
const invoiceStore = useInvoiceStore() //-------------------------> This is just for dev purpose. Remove after.
const agreementStore = useAgreementStore() //-------------------------> This is just for dev purpose. Remove after.
const cityStore = useCityStore()
const stateStore = useStateStore()
const router = useRouter()
const loadingStore = useLoadingStore()
const transitionName = ref('slide')
let previousRoute = null
function getRouteDepth(route) {
  return route.fullPath.split('/').filter(Boolean).length;
}

router.beforeEach((to, from, next) => {
  const toDepth = getRouteDepth(to);
  const fromDepth = getRouteDepth(from);

  transitionName.value = toDepth < fromDepth ? 'slide-reverse' : 'slide';

  next();
});

</script>

<style scoped>
.topNavbar {
  position: sticky;
  top: 0;
  z-index: 1000;
}
.slide-enter-active,
.slide-leave-active {
  transition: transform 0.4s ease;
}
.slide-enter-from {
  transform: translateX(100%);
}
.slide-enter-to {
  transform: translateX(0);
}
.slide-leave-from {
  transform: translateX(0);
}
.slide-leave-to {
  transform: translateX(-100%);
}
.slide-reverse-enter-active,
.slide-reverse-leave-active {
  transition: transform 0.4s ease;
}
.slide-reverse-enter-from {
  transform: translateX(-100%);
}
.slide-reverse-enter-to {
  transform: translateX(0);
}
.slide-reverse-leave-from {
  transform: translateX(0);
}
.slide-reverse-leave-to {
  transform: translateX(100%);
}
.spinner-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.5);
  z-index: 2000;
}

.p-progressspinner {
  position: absolute;
  left: 50%;
  top: 50%;
  transform: translate(-50%, -50%);
  z-index: 2000;
}
.app-container {
  /* Height handled by general-background */
}
</style>
