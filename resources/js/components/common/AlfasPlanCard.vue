<template>
  <Card class="plan-card">
    <template #header>
      <div class="plan-header text-center p-4">
        <i class="pi pi-star" style="font-size: 3rem; color: #ffd700;"></i>
        <h2 class="mt-3 mb-2">Plan de ahorro infinito</h2>
        <p class="text-muted"></p>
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
            <span>Válido en múltiples destinos turísticos</span>
          </div>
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
            <h5>Configurar tu plan</h5>
            <p class="text-muted">Elige tu destino y módulo</p>
          </div>
          <BaseForm @submit="handlePurchase" :validation-schema="validationSchema" autocomplete="off" ref="formRef">
            <AlfaModuleField @update:modelValue="handleModuleSelection" />
            <DestinationSelect />
            <DateField
              name="starting_at"
              label="Fecha de inicio (opcional)"
              :minDate="new Date()"
              placeholder="Hoy"
              showIcon
            />

            <!-- Dynamic Price Display - Only show when module is selected -->
            <div v-if="selectedModule && planPricing?.modules" class="price-preview mb-3 p-3 border rounded">
              <div class="d-flex justify-content-between align-items-center">
                <span class="text-muted">Precio del plan:</span>
                <span class="fw-bold text-primary">{{ formatPrice(currentPrice) }}</span>
              </div>
              <small class="text-muted">
                Módulo: {{ planPricing.modules.find(m => m.id === selectedModule)?.name }}<br>
                Duración: {{ planPricing.modules.find(m => m.id === selectedModule)?.plan_duration }} días
              </small>
            </div>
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
import * as yup from 'yup'
import { computed, ref, onMounted, watch, nextTick } from 'vue'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { DestinationSelect, AlfaModuleField, DateField } from '@/js/components/common/form-fields'
import api from '@/js/services/api'
import { useUserStore } from '@/js/stores/user'
import { NEIGHBORHOOD_CITIES } from '@/js/enums/neighborhoodCities'

const validationSchema = yup.object({
  alfa_module_id: yup.mixed().required('Debe seleccionar un módulo'),
  destination: yup.mixed().required('Debe seleccionar un destino'),
  // Barrio is mandatory when the destination city has real neighborhoods (CABA, Córdoba, ...),
  // because zone-scoped modules (e.g. Hogar) map that neighborhood to its alfa_zone.
  // City-scoped modules (Turismo) ignore it.
  destination_neighborhood: yup.mixed().when('destination', {
    is: (dest) => !!dest && NEIGHBORHOOD_CITIES.includes(dest.id),
    then: (schema) => schema.required('Debe seleccionar un barrio'),
    otherwise: (schema) => schema.nullable(),
  }),
  starting_at: yup.date().nullable().min(new Date(), 'La fecha debe ser hoy o en el futuro')
})

const props = defineProps({
  // SECURITY: Price is now fetched from server, not provided as prop
  priceOverride: {
    type: Number,
    default: null // Allow override for testing, but default to server pricing
  },
  buttonLabel: {
    type: String,
    default: 'Adquiere Plan Ahora'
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
const userStore = useUserStore()

// Reactive state
const showDateSelection = ref(false)
const processing = ref(false)
const serverPrice = ref(0) // No hardcoded defaults
const planPricing = ref(null)
const selectedModule = ref(null) // Start with no module selected
const formRef = ref(null)

// Computed price based on selected module or server data or override
const currentPrice = computed(() => {
  console.log('Computing price - selectedModule:', selectedModule.value, 'planPricing:', planPricing.value) // Debug
  
  if (props.priceOverride) {
    return props.priceOverride
  }
  
  // If a module is selected and we have pricing data, use that module's price
  if (selectedModule.value && planPricing.value?.modules) {
    const module = planPricing.value.modules.find(m => m.id === selectedModule.value)
    console.log('Found module:', module) // Debug
    if (module) {
      return parseFloat(module.client_price || 0)
    }
  }
  
  // Fallback to default server price
  return serverPrice.value
})

const formatPrice = (price) => {
  return `$${price.toFixed(2)}`
}

const handleModuleSelection = (value) => {
  console.log('Module selected:', value) // Debug log
  selectedModule.value = value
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

const handlePurchase = async (formValues) => {
  processing.value = true
  
  try {
    // Validate required fields
    if (!formValues.alfa_module_id) {
      throw new Error('Por favor selecciona un módulo')
    }
    if (!formValues.destination) {
      throw new Error('Por favor selecciona un destino')
    }

    // Get user email from store
    const userEmail = userStore.email
    if (!userEmail) {
      throw new Error('Debes estar logueado para comprar un plan')
    }

    const purchaseData = {
      user_email: userEmail,
      // SECURITY: Removed price - calculated server-side based on module
      alfa_module_id: formValues.alfa_module_id,
      // Carry the chosen barrio INTO the destination object — the backend reads
      // destination.neighborhood_id. Without this merge the selected neighborhood is
      // dropped and the plan is saved without a zone. City-scoped modules (Turismo) ignore it.
      destination: {
        ...formValues.destination,
        neighborhood_id: formValues.destination_neighborhood?.id ?? null,
      },
      // Optional start date - if not provided, starts immediately
      starting_at: formValues.starting_at ? formValues.starting_at.toISOString() : null
    }
    
    // Call MercadoPago API
    const response = await api.createMercadoPagoPlanPayment(purchaseData)
    
    if (response.data.payment_url) {
      // Emit purchase data for parent component
      emit('purchase', purchaseData)
      
      toast.add({
        severity: 'success',
        summary: 'Redirigiendo a MercadoPago',
        detail: `Plan para ${formValues.destination?.name} configurado. Redirigiendo al pago...`,
        life: 3000
      })
      
      // Redirect to MercadoPago
      setTimeout(() => {
        window.location.href = response.data.payment_url
      }, 1500)
    } else {
      throw new Error('No se pudo generar el enlace de pago')
    }
    
  } catch (error) {
    console.error('Payment error:', error)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: error.response?.data?.message || error.message || 'Error al procesar la compra. Intenta nuevamente.',
      life: 5000
    })
  } finally {
    processing.value = false
  }
}

// Watch for module changes to update price dynamically
const updatePriceFromModule = (formValues) => {
  if (formValues?.alfa_module_id && planPricing.value?.modules) {
    selectedModule.value = formValues.alfa_module_id
  }
}

// Fetch plan pricing on component mount
onMounted(async () => {
  try {
    const response = await api.getPlanPricing()
    planPricing.value = response.data
    serverPrice.value = response.data.default_price
    // Don't set default module - let user choose
    // selectedModule.value = 1 // Tourism as default
  } catch (error) {
    console.error('Failed to fetch plan pricing:', error)
    // Keep default fallback price
  }
})
</script>

<style scoped>
/* Plan Card Styles */
.plan-card {
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
  border-radius: 16px;
  overflow: hidden;
  margin-bottom: 2rem;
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
  .plan-features .feature-item {
    justify-content: flex-start;
  }
  
  .date-selection-panel {
    padding: 1rem;
  }
}
</style>
