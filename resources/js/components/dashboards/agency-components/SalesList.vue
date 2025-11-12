<template>
  <div class="service-card p-3">
    <div class="card-header">
      <div class="card-header-content">
        <h3 class="card-title">Mis Ventas</h3>
      </div>
    </div>
    <div class="card-body">
      <div v-if="isLoading" class="loading-state">
        <i class="pi pi-spinner pi-spin"></i>
        <p>Cargando ventas...</p>
      </div>

      <div v-else-if="!sales.length" class="empty-state">
        <i class="pi pi-inbox"></i>
        <p>No hay ventas registradas aún</p>
        <router-link to="/sales/create-sale" custom v-slot="{ navigate }">
          <Button 
            label="Crear Primera Venta" 
            @click="navigate" 
            icon="pi pi-plus"
            class="action-btn primary-btn" 
          />
        </router-link>
      </div>

      <div v-else class="sales-table">
        <div class="sales-header">
          <div class="header-cell">Cliente</div>
          <div class="header-cell">Destino</div>
          <div class="header-cell">Acciones</div>
        </div>
        
        <div 
          v-for="sale in sales" 
          :key="sale.id"
          class="sales-row"
        >
          <div class="row-cell client-info">
            {{ sale.client_display }}
          </div>
          
          <div class="row-cell destination">
            {{ sale.destination || 'No especificado' }}
          </div>
          
          <div class="row-cell actions">
            <router-link 
              :to="`/sale/details/${sale.id}`" 
              custom 
              v-slot="{ navigate }"
            >
              <Button 
                @click="navigate" 
                icon="pi pi-eye"
                class="view-btn"
                size="small"
                v-tooltip="'Ver detalles'"
              />
            </router-link>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { Button } from 'primevue'
import { useInvoiceStore } from '@/js/stores/invoice'

const invoiceStore = useInvoiceStore()
const isLoading = ref(true)

// Computed property to get agency sales from invoices
const sales = computed(() => {
  // Now the API filters invoices on the backend, so we just display them
  return invoiceStore.invoices.map(invoice => ({
    id: invoice.id,
    destination: invoice.plan?.city?.name || 'No especificado',
    client_display: invoice.plan?.user_email || 'Email no disponible'
  }))
})

const formatCurrency = (amount) => {
  return new Intl.NumberFormat('es-AR', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  }).format(amount)
}

onMounted(async () => {
  try {
    await invoiceStore.loadInvoices()
  } catch (error) {
    console.error('Error loading sales:', error)
  } finally {
    isLoading.value = false
  }
})
</script>

<style lang="scss" scoped>
.loading-state, .empty-state {
  text-align: center;
  padding: 2rem;
  color: #6c757d;
  
  i {
    font-size: 2rem;
    margin-bottom: 1rem;
    color: #3291a1;
  }
  
  p {
    margin-bottom: 1.5rem;
    font-size: 1rem;
  }
}

.sales-table {
  .sales-header {
    display: grid;
    grid-template-columns: 2fr 2fr 80px;
    gap: 1rem;
    padding: 1rem 0;
    border-bottom: 2px solid rgba(50, 145, 161, 0.1);
    margin-bottom: 0.5rem;
    
    .header-cell {
      font-weight: 600;
      color: #3291a1;
      font-size: 0.9rem;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }
  }
  
  .sales-row {
    display: grid;
    grid-template-columns: 2fr 2fr 80px;
    gap: 1rem;
    padding: 1rem 0;
    border-bottom: 1px solid #e9ecef;
    transition: all 0.2s ease;
    
    &:hover {
      background: rgba(50, 145, 161, 0.05);
      transform: translateY(-1px);
    }
    
    .row-cell {
      display: flex;
      flex-direction: column;
      justify-content: center;
    }
    
    .client-info {
      .client-email {
        font-weight: 500;
        color: #2c3e50;
        font-size: 0.9rem;
      }
      
      .client-name {
        color: #6c757d;
        font-size: 0.8rem;
        margin-top: 0.25rem;
      }
    }
    
    .destination {
      color: #495057;
      font-weight: 500;
    }
    
    .amount {
      color: #3291a1;
      font-weight: 600;
      font-size: 1rem;
    }
    
    .actions {
      justify-content: center;
      
      .view-btn {
        background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
        border: none;
        color: white;
        width: 32px;
        height: 32px;
        border-radius: 6px;
        
        &:hover {
          transform: translateY(-1px);
          box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
        }
      }
    }
  }
}

// Responsive design
@media (max-width: 768px) {
  .sales-table {
    .sales-header,
    .sales-row {
      grid-template-columns: 1fr;
      gap: 0.5rem;
    }
    
    .sales-header {
      display: none; // Hide headers on mobile
    }
    
    .sales-row {
      background: #f8f9fa;
      border-radius: 8px;
      margin-bottom: 0.5rem;
      padding: 1rem;
      border: none;
      
      .row-cell {
        padding: 0.25rem 0;
        
        &::before {
          content: attr(data-label);
          font-weight: 600;
          color: #3291a1;
          margin-right: 0.5rem;
        }
      }
      
      .client-info::before { content: "Cliente: "; }
      .destination::before { content: "Destino: "; }
      .amount::before { content: "Monto: "; }
      .actions::before { content: ""; }
      
      .actions {
        justify-content: flex-end;
        margin-top: 0.5rem;
      }
    }
  }
}
</style>