<template>
  <div class="plan-failure-container">
    <div class="failure-card">
      <div class="failure-header">
        <i class="pi pi-times-circle failure-icon"></i>
        <h1 class="failure-title">Pago no completado</h1>
        <p class="failure-subtitle">No pudimos confirmar tu pago</p>
      </div>

      <div class="failure-content">
        <div class="info-section">
          <p>Es posible que el pago haya sido cancelado, rechazado o que todavía esté siendo procesado por MercadoPago.</p>
          <p>No se realizó ningún cargo ni se creó ningún plan.</p>
        </div>

        <div class="important-note">
          <i class="pi pi-info-circle"></i>
          <p>
            Si el dinero fue descontado de tu cuenta, comunicate con soporte y lo resolveremos a la brevedad.
          </p>
        </div>

        <div class="action-buttons">
          <Button
            label="Volver e intentar de nuevo"
            icon="pi pi-arrow-left"
            class="p-button-lg p-button-primary"
            @click="goBack"
          />
          <Button
            label="Contactar soporte"
            icon="pi pi-headphones"
            class="p-button-lg p-button-outlined"
            @click="contactSupport"
          />
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue'
import { useRouter } from 'vue-router'
import { useToast } from 'primevue/usetoast'

const router = useRouter()
const toast = useToast()

const goBack = () => {
  router.push('/')
}

const contactSupport = () => {
  toast.add({
    severity: 'info',
    summary: 'Contactar Soporte',
    detail: 'Funcionalidad de soporte en desarrollo',
    life: 3000
  })
}
</script>

<style scoped>
.plan-failure-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.failure-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.1);
  max-width: 600px;
  width: 100%;
  overflow: hidden;
}

.failure-header {
  background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
  color: white;
  text-align: center;
  padding: 2rem;
}

.failure-icon {
  font-size: 4rem;
  margin-bottom: 1rem;
}

.failure-title {
  font-size: 2.5rem;
  font-weight: bold;
  margin-bottom: 0.5rem;
}

.failure-subtitle {
  font-size: 1.2rem;
  opacity: 0.9;
  margin: 0;
}

.failure-content {
  padding: 2.5rem;
}

.info-section {
  margin-bottom: 2rem;
  color: #495057;
  line-height: 1.6;
}

.info-section p {
  margin-bottom: 0.75rem;
}

.important-note {
  background: #fff3cd;
  border: 1px solid #ffc107;
  border-radius: 8px;
  padding: 1rem;
  display: flex;
  align-items: flex-start;
  gap: 0.75rem;
  margin-bottom: 2rem;
}

.important-note i {
  color: #856404;
  font-size: 1.2rem;
  margin-top: 0.1rem;
  flex-shrink: 0;
}

.important-note p {
  color: #533f03;
  margin: 0;
  line-height: 1.5;
}

.action-buttons {
  display: flex;
  gap: 1rem;
  justify-content: center;
  flex-wrap: wrap;
}

@media (max-width: 768px) {
  .failure-header {
    padding: 2rem 1.5rem;
  }

  .failure-icon {
    font-size: 3rem;
  }

  .failure-title {
    font-size: 2rem;
  }

  .failure-content {
    padding: 2rem 1.5rem;
  }

  .action-buttons {
    flex-direction: column;
  }
}
</style>
