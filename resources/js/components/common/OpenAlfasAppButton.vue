<template>
  <a
    v-if="shouldShowButton"
    :href="intentUrl"
    class="p-button p-component p-button-lg open-alfas-app-btn"
    @click="openApp"
  >
    <i class="pi pi-mobile p-button-icon p-button-icon-left"></i>
    <span class="p-button-label">{{ label }}</span>
  </a>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  label: {
    type: String,
    default: 'Volver a la App Alfas'
  },
  scheme: {
    type: String,
    default: 'alfas'
  },
  packageName: {
    type: String,
    default: 'com.will.alfas'
  },
  path: {
    type: String,
    default: 'open'
  },
  fallbackUrl: {
    type: String,
    default: 'https://alphas.onrender.com/'
  }
})

const shouldShowButton = computed(() => {
  // Hide if already inside the native Android WebView bridge (window.AndroidApp)
  if (typeof window !== 'undefined' && window.AndroidApp) {
    return false
  }
  return true
})

const intentUrl = computed(() => {
  return `intent://${props.path}#Intent;scheme=${props.scheme};package=${props.packageName};S.browser_fallback_url=${encodeURIComponent(props.fallbackUrl)};end`
})

const openApp = () => {
  if (!navigator.userAgent.match(/Android/i)) {
    window.location.href = `${props.scheme}://${props.path}`
  }
}
</script>

<style scoped>
.open-alfas-app-btn {
  background: linear-gradient(135deg, #3291a1 0%, #1a5b66 100%);
  border: none;
  color: #ffffff !important;
  text-decoration: none;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0.75rem 1.5rem;
  border-radius: 12px;
  font-weight: 600;
  box-shadow: 0 4px 15px rgba(50, 145, 161, 0.3);
  transition: all 0.3s ease;
  cursor: pointer;
}

.open-alfas-app-btn:hover {
  background: linear-gradient(135deg, #2b7d8b 0%, #144851 100%);
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(50, 145, 161, 0.4);
  color: #ffffff !important;
}

.open-alfas-app-btn:active {
  transform: translateY(0);
}
</style>
