<template>
  <header class="modern-navbar">
    <div class="navbar-container">
      <!-- Logo Section -->
      <div class="navbar-brand">
        <router-link to="/" class="brand-link">
          <img src="@/assets/logo.png" alt="Alfas Logo" class="brand-logo" />
          <span class="brand-text">Alfas</span>
        </router-link>
      </div>
      
      <!-- Navigation Actions -->
      <nav class="navbar-nav">
        <div class="nav-items">
          
          <router-link 
            to="/" 
            class="nav-item"
            v-slot="{ isActive }"
            custom
          >
            <button class="nav-button" :class="{ active: isActive }" @click="$router.push('/')">
              <i class="pi pi-home"></i>
              <span class="nav-label">Inicio</span>
            </button>
          </router-link>
          
          <router-link 
            :to="settingsPath" 
            class="nav-item"
            v-slot="{ isActive }"
            custom
          >
            <button class="nav-button" :class="{ active: isActive }" @click="$router.push(settingsPath)">
              <i class="pi pi-user"></i>
              <span class="nav-label">Perfil</span>
            </button>
          </router-link>

          <div v-if="showCredit" class="nav-item">
            <div class="nav-button credit-button" aria-live="polite">
              <i class="pi pi-wallet"></i>
              <span class="nav-label">
                Credito {{ formattedCredit }}
              </span>
            </div>
          </div>
          
          <button 
            v-if="userStore.isLoggedIn" 
            class="nav-button logout-button"
            @click="logout"
          >
            <i class="pi pi-sign-out"></i>
            <span class="nav-label">Salir</span>
          </button>
        </div>
      </nav>
    </div>
  </header>
</template>

<script setup>
import { useRouter } from 'vue-router';
import api from '@/js/services/api';
import { useUserStore } from '@/js/stores/user';
import { computed, onMounted, ref, watch } from 'vue';

const router = useRouter();
const userStore = useUserStore();
const creditData = ref(null);
const creditLoading = ref(false);

const settingsPath = computed(() => {
  switch (userStore.role) {
    case 'admin':
      return '/admin/user-settings';
    case 'agency_user':
      return '/sales/user-settings';
    case 'host_user':
      return '/host/user-settings';
    case 'business_user':
      return '/business/user-settings';
    case 'client':
      return '/client/user-settings';
    case 'external_user':
      return '/external/user-settings';
    default:
      return '/user-settings';
  }
});

const showCredit = computed(() => {
  return userStore.isLoggedIn && (userStore.role === 'agency_user' || userStore.role === 'business_user');
});

const formattedCredit = computed(() => {
  const available = Number(creditData.value?.available_credit || 0);
  return `$${available.toFixed(2)}`;
});

const loadCredits = async () => {
  if (!showCredit.value || creditLoading.value) return;
  creditLoading.value = true;
  try {
    const response = await api.getCredits();
    creditData.value = response.data.data;
  } catch (error) {
    console.error('Failed to load credits for navbar:', error);
  } finally {
    creditLoading.value = false;
  }
};

const logout = async () => {
  try {
    await api.logout();
  } catch (error) {
    console.log(error);
  } finally {
    userStore.clearUser();
    creditData.value = null;
    document.cookie = "laravel_session=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/;";
    router.push('/login');
  }
};

onMounted(() => {
  loadCredits();
});

watch(
  () => [userStore.role, userStore.isLoggedIn],
  () => {
    creditData.value = null;
    loadCredits();
  }
);

</script>

<style lang="scss" scoped>
/* Modern Navbar Container */
.modern-navbar {
  position: sticky;
  top: 0;
  z-index: 1000;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  backdrop-filter: blur(20px);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
  transition: all 0.3s ease;
}

.navbar-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1.5rem;
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 70px;
}

/* Brand Section */
.navbar-brand {
  display: flex;
  align-items: center;
}

.brand-link {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  text-decoration: none;
  color: white;
  transition: all 0.3s ease;
  padding: 0.5rem;
  border-radius: 12px;
}

.brand-link:hover {
  background: rgba(255, 255, 255, 0.1);
  transform: translateY(-1px);
  color: white;
  text-decoration: none;
}

.brand-logo {
  height: 40px;
  width: auto;
  transition: all 0.3s ease;
  filter: drop-shadow(0 4px 15px rgba(255, 255, 255, 0.2));
}

.brand-text {
  font-size: 1.5rem;
  font-weight: 700;
  color: white;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Navigation */
.navbar-nav {
  display: flex;
  align-items: center;
}

.nav-items {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.nav-button {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1rem;
  background: rgba(255, 255, 255, 0.1);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 12px;
  color: white;
  font-size: 0.9rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
  text-decoration: none;
  backdrop-filter: blur(10px);
}

.nav-button:hover {
  background: rgba(255, 255, 255, 0.2);
  border-color: rgba(255, 255, 255, 0.4);
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
  color: white;
}

.nav-button.active {
  background: rgba(255, 255, 255, 0.25);
  border-color: rgba($highlight-primary, 0.6);
  box-shadow: 0 4px 20px rgba($highlight-primary, 0.2);
}

.nav-button i {
  font-size: 1.1rem;
  transition: all 0.3s ease;
}

.nav-label {
  font-weight: 600;
  white-space: nowrap;
}

.credit-button {
  cursor: default;
  pointer-events: none;
  background: rgba(255, 255, 255, 0.18);
  border-color: rgba(255, 255, 255, 0.3);
}

/* Logout Button Special Styling */
.logout-button {
  background: rgba(239, 68, 68, 0.2);
  border-color: rgba(239, 68, 68, 0.3);
}

.logout-button:hover {
  background: rgba(239, 68, 68, 0.3);
  border-color: rgba(239, 68, 68, 0.5);
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(239, 68, 68, 0.2);
}

/* Responsive Design */
@media (max-width: 768px) {
  .navbar-container {
    padding: 0 1rem;
    height: 60px;
  }
  
  .brand-logo {
    height: 32px;
  }
  
  .brand-text {
    font-size: 1.25rem;
  }
  
  .nav-items {
    gap: 0.25rem;
  }
  
  .nav-button {
    padding: 0.5rem 0.75rem;
    font-size: 0.85rem;
  }
  
  .nav-label {
    display: none;
  }
  
  .nav-button i {
    font-size: 1.2rem;
  }
}

@media (max-width: 480px) {
  .navbar-container {
    padding: 0 0.75rem;
    height: 55px;
  }
  
  .brand-link {
    gap: 0.5rem;
  }
  
  .brand-logo {
    height: 28px;
  }
  
  .brand-text {
    font-size: 1.1rem;
  }
  
  .nav-button {
    padding: 0.5rem;
    min-width: 44px;
    justify-content: center;
  }
}

/* Enhanced hover animations */
.brand-link:hover .brand-logo {
  transform: scale(1.05);
  filter: drop-shadow(0 6px 20px rgba($highlight-primary, 0.3));
}

.nav-button:hover i {
  transform: scale(1.1);
}

/* Active state animations */
.nav-button.active i {
  color: $highlight-primary;
  text-shadow: 0 0 10px rgba($highlight-primary, 0.5);
}

/* Smooth scrolling effect */
.modern-navbar {
  animation: slideDown 0.5s ease-out;
}

@keyframes slideDown {
  from {
    transform: translateY(-100%);
    opacity: 0;
  }
  to {
    transform: translateY(0);
    opacity: 1;
  }
}
</style>
