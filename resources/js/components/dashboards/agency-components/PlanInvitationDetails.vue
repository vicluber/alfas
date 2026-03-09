<template>
  <div class="dashboard-container bg-pattern-2">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-receipt"></i>
          </div>
          <h1 class="dashboard-title">Detalles de Invitación de Plan</h1>
          <p class="dashboard-subtitle">Información detallada de la invitación de plan enviada</p>
        </div>
      </div>

      <!-- Loading State -->
      <div class="dashboard-body" v-if="isLoading">
        <div class="modern-card">
          <div class="modern-card-body" style="text-align: center; padding: 3rem;">
            <i class="pi pi-spinner pi-spin" style="font-size: 2rem; color: #3291a1;"></i>
            <p style="margin-top: 1rem; color: #6c757d;">Cargando detalles de la invitación...</p>
          </div>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body" v-else-if="invoice">

        <!-- Plan Information Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-shopping-cart"></i>
            <h3>Plan Adquirido</h3>
          </div>
          <div class="modern-card-body">
            <div class="info-grid">
              <div class="info-item">
                <label>Módulo</label>
                <span>{{ invoice.plan?.alfaModule?.name || 'No especificado' }}</span>
              </div>
              <div class="info-item">
                <label>Destino</label>
                <span>{{ invoice.plan?.city?.name || 'No especificado' }}</span>
              </div>
              <div class="info-item">
                <label>Fechas de Vigencia</label>
                <span>{{ formatDateRange(invoice.plan?.starting_at, invoice.plan?.ending_at) }}</span>
              </div>
              <div class="info-item">
                <label>Estado del Plan</label>
                <span class="plan-status" :class="planStatusClass">
                  <i :class="planStatusIcon"></i>
                  {{ planStatusText }}
                </span>
              </div>
            </div>
          </div>
        </div>

        <!-- Invoice Information Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-file"></i>
            <h3>Información de Facturación</h3>
          </div>
          <div class="modern-card-body">
            <div class="info-grid">
              <div class="info-item">
                <label>Número de Factura</label>
                <span class="invoice-number">{{ invoice.invoice_id }}</span>
              </div>
              <div class="info-item">
                <label>Total Pagado</label>
                <span class="amount">{{ formatCurrency(invoice.total_price) }}</span>
              </div>
              <div class="info-item">
                <label>Tipo de Transacción</label>
                <span>Invitación de Plan por Agencia</span>
              </div>
              <div class="info-item">
                <label>Fecha de Invitación</label>
                <span>{{ formatDate(invoice.created_at) }}</span>
              </div>
            </div>
          </div>
        </div>

        <!-- Recipient Information Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-user"></i>
            <h3>Destinatario del Plan</h3>
          </div>
          <div class="modern-card-body">
            <div class="info-grid">
              <div class="info-item">
                <label>Email</label>
                <span class="email">{{ invoice.plan?.user_email || 'No especificado' }}</span>
              </div>
              <div class="info-item" v-if="recipientUser">
                <label>Nombre</label>
                <span>{{ recipientUser.first_name }} {{ recipientUser.last_name }}</span>
              </div>
              <div class="info-item">
                <label>Estado de Invitación</label>
                <span class="invitation-status" :class="invitationStatusClass">
                  <i :class="invitationStatusIcon"></i>
                  {{ invitationStatusText }}
                </span>
              </div>
              <div class="info-item" v-if="!recipientUser">
                <label>Nota</label>
                <span class="note">El usuario aún no ha aceptado la invitación</span>
              </div>
            </div>
          </div>
        </div>

        <!-- Actions Section -->
        <div class="actions-section">
          <Button
            @click="goBack"
            label="Volver a Invitaciones"
            icon="pi pi-arrow-left"
            class="secondary-btn"
          />
        </div>

      </div>

      <!-- Error State -->
      <div class="dashboard-body" v-else>
        <div class="modern-card">
          <div class="modern-card-body" style="text-align: center; padding: 3rem;">
            <i class="pi pi-exclamation-triangle" style="font-size: 2rem; color: #ef4444;"></i>
            <p style="margin-top: 1rem; color: #6c757d;">No se pudo cargar la invitación solicitada.</p>
            <Button
              @click="goBack"
              label="Volver a Invitaciones"
              icon="pi pi-arrow-left"
              class="secondary-btn"
              style="margin-top: 1rem;"
            />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { Button, useToast } from 'primevue'
import { useRoute, useRouter } from 'vue-router'
import { useInvoiceStore } from '@/js/stores/invoice'
import api from '@/js/services/api'

const route = useRoute()
const router = useRouter()
const toast = useToast()
const invoiceStore = useInvoiceStore()

const invoice = ref(null)
const recipientUser = ref(null)
const isLoading = ref(true)

const fetchInvoiceDetails = async () => {
  try {
    const invoiceId = route.params.id
    
    // Get invoice from store
    let invoiceData = invoiceStore.getInvoiceById(invoiceId)
    if (!invoiceData) {
      await invoiceStore.loadInvoices()
      invoiceData = invoiceStore.getInvoiceById(invoiceId)
    }

    if (!invoiceData) {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Invitación no encontrada.',
        life: 3000,
      })
      router.push('/')
      return
    }

    invoice.value = invoiceData

    // Check if invitation was accepted by looking at plan.active
    if (invoiceData.plan?.active) {
      // Invitation was accepted - user exists and registered
      // We could try to fetch user data here if needed in the future
      recipientUser.value = { accepted: true }
    } else {
      // Invitation is still pending
      recipientUser.value = null
    }

  } catch (error) {
    console.error('Error fetching invoice details:', error)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al cargar los detalles de la invitación.',
      life: 3000,
    })
  } finally {
    isLoading.value = false
  }
}

// Computed properties for status display
const planStatusText = computed(() => {
  if (!invoice.value?.plan) return 'Estado desconocido'
  
  const plan = invoice.value.plan
  const now = new Date()
  const startDate = new Date(plan.starting_at)
  const endDate = new Date(plan.ending_at)
  
  // Estado del Plan = validity by dates (regardless of invitation acceptance)
  if (now < startDate) return 'Programado'
  if (now > endDate) return 'Expirado' 
  return 'Vigente'
})

const planStatusClass = computed(() => {
  const status = planStatusText.value
  if (status === 'Vigente') return 'status-active'
  if (status === 'Programado') return 'status-scheduled' 
  if (status === 'Expirado') return 'status-expired'
  return 'status-pending'
})

const planStatusIcon = computed(() => {
  const status = planStatusText.value
  if (status === 'Vigente') return 'pi pi-check-circle'
  if (status === 'Programado') return 'pi pi-clock'
  if (status === 'Expirado') return 'pi pi-times-circle'
  return 'pi pi-hourglass'
})

const invitationStatusText = computed(() => {
  return recipientUser.value ? 'Aceptada' : 'Pendiente'
})

const invitationStatusClass = computed(() => {
  return recipientUser.value ? 'status-accepted' : 'status-pending'
})

const invitationStatusIcon = computed(() => {
  return recipientUser.value ? 'pi pi-check' : 'pi pi-clock'
})

// Helper functions
const formatCurrency = (amount) => {
  return new Intl.NumberFormat('es-AR', {
    style: 'currency',
    currency: 'ARS'
  }).format(amount)
}

const formatDate = (dateString) => {
  if (!dateString) return 'No especificada'
  return new Date(dateString).toLocaleDateString('es-AR')
}

const formatDateRange = (startDate, endDate) => {
  if (!startDate || !endDate) return 'No especificado'
  return `${formatDate(startDate)} - ${formatDate(endDate)}`
}

const goBack = () => {
  router.push('/')
}

onMounted(fetchInvoiceDetails)
</script>

<style lang="scss" scoped>
.info-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 1.5rem;
}

.info-item {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  
  label {
    font-weight: 600;
    color: #3291a1;
    font-size: 0.9rem;
    text-transform: uppercase;
    letter-spacing: 0.5px;
  }
  
  span {
    color: #2c3e50;
    font-size: 1rem;
    
    &.invoice-number {
      font-family: monospace;
      background: rgba(50, 145, 161, 0.1);
      padding: 0.5rem;
      border-radius: 6px;
      font-weight: 500;
    }
    
    &.amount {
      font-weight: 600;
      font-size: 1.1rem;
      color: #3291a1;
    }
    
    &.email {
      font-family: monospace;
      background: rgba(50, 145, 161, 0.05);
      padding: 0.25rem 0.5rem;
      border-radius: 4px;
    }
    
    &.note {
      font-style: italic;
      color: #6c757d;
      font-size: 0.9rem;
    }
  }
}

.plan-status, .invitation-status {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  font-weight: 500;
  padding: 0.5rem 0.75rem;
  border-radius: 8px;
  font-size: 0.9rem;
  
  i {
    font-size: 1rem;
  }
}

.status-active {
  background: rgba(40, 167, 69, 0.1);
  color: #28a745;
  border: 1px solid rgba(40, 167, 69, 0.2);
}

.status-scheduled {
  background: rgba(255, 193, 7, 0.1);
  color: #ffc107;
  border: 1px solid rgba(255, 193, 7, 0.2);
}

.status-expired {
  background: rgba(239, 68, 68, 0.1);
  color: #ef4444;
  border: 1px solid rgba(239, 68, 68, 0.2);
}

.status-pending {
  background: rgba(108, 117, 125, 0.1);
  color: #6c757d;
  border: 1px solid rgba(108, 117, 125, 0.2);
}

.status-accepted {
  background: rgba(40, 167, 69, 0.1);
  color: #28a745;
  border: 1px solid rgba(40, 167, 69, 0.2);
}

.actions-section {
  padding: 2rem 0;
  text-align: center;
}

.secondary-btn {
  background: rgba(108, 117, 125, 0.1);
  border: 1px solid #6c757d;
  color: #6c757d;
  
  &:hover {
    background: #6c757d;
    color: white;
    transform: translateY(-1px);
  }
}

// Responsive design
@media (max-width: 768px) {
  .info-grid {
    grid-template-columns: 1fr;
    gap: 1rem;
  }
  
  .info-item {
    span.invoice-number,
    span.email {
      word-break: break-all;
    }
  }
}
</style>
