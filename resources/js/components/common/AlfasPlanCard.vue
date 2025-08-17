<template>
  <Card class="plan-card">
    <template #header>
      <div class="plan-header text-center p-4">
        <i class="pi pi-star text-primary" style="font-size: 3rem;"></i>
        <h2 class="mt-3 mb-2">Plan Infinite Savings</h2>
        <p class="text-muted">Accede a descuentos exclusivos en todo el mundo</p>
      </div>
    </template>
    <template #content>
      <div class="plan-content text-center">
        <div class="plan-features mb-4">
          <div class="feature-item mb-3">
            <i class="pi pi-check-circle text-success me-2"></i>
            <span>Descuentos exclusivos en productos locales</span>
          </div>
          <div class="feature-item mb-3">
            <i class="pi pi-check-circle text-success me-2"></i>
            <span>Acceso al marketplace global de descuentos</span>
          </div>
          <div class="feature-item mb-3">
            <i class="pi pi-check-circle text-success me-2"></i>
            <span>Reventa de descuentos no utilizados</span>
          </div>
          <div class="feature-item mb-3">
            <i class="pi pi-check-circle text-success me-2"></i>
            <span>Válido en múltiples destinos turísticos</span>
          </div>
        </div>
        <div class="plan-price mb-4">
          <span class="price-amount">{{ formatPrice(price) }}</span>
          <span class="price-period">/{{ periodLabel }}</span>
        </div>
        <Button 
          :label="buttonLabel" 
          icon="pi pi-shopping-cart" 
          class="p-button-lg p-button-success w-100"
          :disabled="disabled"
          @click="handlePurchase"
        />
      </div>
    </template>
  </Card>
</template>

<script setup>
import { Card, Button } from 'primevue'
import { useToast } from 'primevue/usetoast'
import { computed } from 'vue'

const props = defineProps({
  price: {
    type: Number,
    default: 29.99
  },
  period: {
    type: String,
    default: 'month',
    validator: (value) => ['month', 'year', 'week'].includes(value)
  },
  buttonLabel: {
    type: String,
    default: 'Adquirir Plan Ahora'
  },
  disabled: {
    type: Boolean,
    default: false
  },
  customAction: {
    type: Function,
    default: null
  }
})

const emit = defineEmits(['purchase'])

const toast = useToast()

const periodLabel = computed(() => {
  const labels = {
    month: 'mes',
    year: 'año', 
    week: 'semana'
  }
  return labels[props.period] || 'mes'
})

const formatPrice = (price) => {
  return `$${price.toFixed(2)}`
}

const handlePurchase = () => {
  if (props.customAction) {
    props.customAction()
  } else {
    emit('purchase', {
      price: props.price,
      period: props.period
    })
    
    toast.add({
      severity: 'info',
      summary: 'Plan de Compra',
      detail: 'Funcionalidad de compra del plan en desarrollo',
      life: 3000
    })
  }
}
</script>

<style scoped>
/* Plan Card Styles */
.plan-card {
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
  border-radius: 16px;
  overflow: hidden;
}

.plan-header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.plan-features .feature-item {
  display: flex;
  align-items: center;
  justify-content: center;
}

.plan-price {
  display: flex;
  align-items: baseline;
  justify-content: center;
  gap: 0.5rem;
}

.price-amount {
  font-size: 2.5rem;
  font-weight: bold;
  color: var(--primary-color);
}

.price-period {
  font-size: 1.2rem;
  color: #6c757d;
}

/* Responsive Design */
@media (max-width: 768px) {
  .price-amount {
    font-size: 2rem;
  }
  
  .plan-features .feature-item {
    justify-content: flex-start;
  }
}
</style>