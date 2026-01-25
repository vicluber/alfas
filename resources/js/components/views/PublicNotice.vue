<template>
  <div class="notice-page">
    <div class="notice-card">
      <div class="notice-header" :class="statusClass">
        <i :class="iconClass"></i>
        <h1>{{ title }}</h1>
        <p>{{ subtitle }}</p>
      </div>
      <div class="notice-body">
        <p v-if="message" class="notice-message">{{ message }}</p>
        <p v-if="referenceCode" class="notice-reference">
          Código de referencia: <strong>{{ referenceCode }}</strong>
        </p>
        <div class="notice-actions">
          <RouterLink class="notice-button" to="/">Volver al inicio</RouterLink>
          <RouterLink class="notice-button secondary" to="/login">Ingresar</RouterLink>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRoute } from 'vue-router'

const route = useRoute()

const type = computed(() => route.query.type || 'generic')
const state = computed(() => route.query.state || 'success')
const referenceCode = computed(() => route.query.ref || '')

const content = computed(() => {
  if (type.value === 'purchase_use') {
    if (state.value === 'used') {
      return {
        title: '¡Producto usado!',
        subtitle: 'El producto fue marcado como utilizado correctamente.',
        message: 'Puedes mostrar este mensaje al negocio si es necesario.',
        status: 'success',
      }
    }
    if (state.value === 'already_used') {
      return {
        title: 'Este producto ya fue usado',
        subtitle: 'No puedes usarlo nuevamente.',
        message: 'Si crees que esto es un error, contáctanos.',
        status: 'warning',
      }
    }
    if (state.value === 'invalid_state') {
      return {
        title: 'No se pudo usar el producto',
        subtitle: 'El estado actual no permite usarlo.',
        message: 'Intenta nuevamente desde la app o contáctanos.',
        status: 'error',
      }
    }
  }

  return {
    title: 'Acción completada',
    subtitle: 'La solicitud fue procesada.',
    message: '',
    status: 'success',
  }
})

const title = computed(() => content.value.title)
const subtitle = computed(() => content.value.subtitle)
const message = computed(() => content.value.message)

const statusClass = computed(() => `status-${content.value.status}`)
const iconClass = computed(() => {
  if (content.value.status === 'success') return 'pi pi-check-circle'
  if (content.value.status === 'warning') return 'pi pi-exclamation-triangle'
  return 'pi pi-times-circle'
})
</script>

<style scoped>
.notice-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
  background: linear-gradient(135deg, #f0f7f8 0%, #e7f0f2 100%);
}

.notice-card {
  width: 100%;
  max-width: 520px;
  background: #fff;
  border-radius: 20px;
  box-shadow: 0 16px 40px rgba(0, 0, 0, 0.12);
  overflow: hidden;
}

.notice-header {
  padding: 2.25rem 2rem 1.5rem;
  text-align: center;
  color: #fff;
}

.notice-header i {
  font-size: 3rem;
  margin-bottom: 0.75rem;
}

.notice-header h1 {
  margin: 0 0 0.5rem;
  font-size: 1.6rem;
}

.notice-header p {
  margin: 0;
  opacity: 0.95;
}

.status-success {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
}

.status-warning {
  background: linear-gradient(135deg, #f0ad4e 0%, #ec971f 100%);
}

.status-error {
  background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%);
}

.notice-body {
  padding: 1.75rem 2rem 2rem;
  text-align: center;
}

.notice-message {
  margin: 0 0 1rem;
  color: #495057;
}

.notice-reference {
  margin: 0 0 1.5rem;
  color: #212529;
}

.notice-actions {
  display: flex;
  gap: 0.75rem;
  justify-content: center;
  flex-wrap: wrap;
}

.notice-button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0.6rem 1.25rem;
  border-radius: 12px;
  background: #3291a1;
  color: #fff;
  text-decoration: none;
  font-weight: 600;
  transition: 0.2s ease;
}

.notice-button.secondary {
  background: #f1f3f5;
  color: #2c3e50;
}

.notice-button:hover {
  transform: translateY(-1px);
  box-shadow: 0 8px 20px rgba(50, 145, 161, 0.25);
}
</style>
