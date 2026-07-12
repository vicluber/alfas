<template>
  <Button
    label="Contactar soporte"
    icon="pi pi-headphones"
    class="p-button-lg p-button-outlined"
    @click="openSupport"
  />
</template>

<script setup>
import { Button } from 'primevue'

const openSupport = () => {
  window.open('https://alfas.com.ar/soporte-de-alfas-2/', '_blank', 'noopener,noreferrer')
}
</script>
