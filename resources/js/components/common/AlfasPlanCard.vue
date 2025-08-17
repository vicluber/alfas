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
          @click="toggleDateSelection"
        />
        
        <!-- Date Selection Accordion -->
        <div v-if="showDateSelection" class="date-selection-panel mt-4">
          <div class="panel-header mb-3">
            <h5>Seleccionar fechas del plan</h5>
            <p class="text-muted">Elige el período de actividad de tu plan</p>
          </div>
          <BaseForm @submit="handlePurchaseWithDates" autocomplete="off">
            <DateRangeField className="mb-3" />
            <div class="purchase-actions mt-4">
              <Button 
                type="submit"
                label="Comprar con MercadoPago" 
                icon="pi pi-credit-card"
                class="p-button-lg p-button-primary w-100 mb-2"
                :loading="processing"
              />
              <Button 
                label="Cancelar" 
                icon="pi pi-times"
                class="p-button-lg p-button-outlined w-100"
                @click="cancelDateSelection"
              />
            </div>
          </BaseForm>
        </div>
      </div>
    </template>
  </Card>
</template>

<script setup>
import { Card, Button } from 'primevue'
import { useToast } from 'primevue/usetoast'
import { computed, ref } from 'vue'
import BaseForm from '@/js/components/common/BaseForm.vue'
import DateRangeField from '@/js/components/common/form-fields/DateRangeField.vue'
import api from '@/js/services/api'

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

// Reactive state
const showDateSelection = ref(false)
const processing = ref(false)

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

const toggleDateSelection = () => {
  if (props.customAction) {
    props.customAction()
  } else {
    showDateSelection.value = !showDateSelection.value
  }
}

const cancelDateSelection = () => {
  showDateSelection.value = false
}

const handlePurchaseWithDates = async (formValues) => {
  processing.value = true
  
  try {
    const purchaseData = {
      price: props.price,
      period: props.period,
      startDate: formValues.startDate,
      finishDate: formValues.finishDate
    }
    
    // TODO: Replace with actual MercadoPago integration
    // const response = await api.createMercadoPagoPayment(purchaseData)
    // window.location.href = response.data.checkout_url
    
    emit('purchase', purchaseData)
    
    toast.add({
      severity: 'success',
      summary: 'Plan Seleccionado',
      detail: `Plan configurado del ${formValues.startDate} al ${formValues.finishDate}. Integrando MercadoPago...`,
      life: 5000
    })
    
    // Simulate MercadoPago redirect
    setTimeout(() => {
      toast.add({
        severity: 'info',
        summary: 'MercadoPago',
        detail: 'Redirigiendo a MercadoPago para el pago...',
        life: 3000
      })
    }, 1000)
    
  } catch (error) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al procesar la compra. Intenta nuevamente.',
      life: 3000
    })
  } finally {
    processing.value = false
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

/* Date Selection Panel */
.date-selection-panel {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 1.5rem;
  border: 1px solid #e9ecef;
  text-align: left;
  animation: slideDown 0.3s ease-in-out;
}

.panel-header h5 {
  color: #495057;
  margin-bottom: 0.5rem;
}

.panel-header p {
  font-size: 0.9rem;
  margin-bottom: 0;
}

.purchase-actions {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

/* Animation */
@keyframes slideDown {
  from {
    opacity: 0;
    transform: translateY(-10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Responsive Design */
@media (max-width: 768px) {
  .price-amount {
    font-size: 2rem;
  }
  
  .plan-features .feature-item {
    justify-content: flex-start;
  }
  
  .date-selection-panel {
    padding: 1rem;
  }
}
</style>