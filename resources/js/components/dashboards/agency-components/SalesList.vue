<template>
  <div class="service-card">
    <div class="card-header">
      <div class="card-header-content">
        <i class="pi pi-list card-icon"></i>
        <h3 class="card-title">Registro</h3>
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
/* Service Card */
.service-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.15);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  margin-bottom: 2rem;
}

/* Card Header */
.card-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  padding: 2rem;
  position: relative;
  overflow: hidden;

  &::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="registry-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1.5" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23registry-pattern)"/></svg>');
    opacity: 0.3;
  }
}

.card-header-content {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  gap: 1rem;
}

.card-icon {
  font-size: 1.5rem;
  color: #ffd700;
  text-shadow: 0 4px 20px rgba(255, 215, 0, 0.3);
}

.card-title {
  font-size: 1.5rem;
  font-weight: 700;
  margin: 0;
  color: white;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Card Body */
.card-body {
  padding: 2rem;
}

/* Loading & Empty States */
.loading-state,
.empty-state {
  text-align: center;
  padding: 3rem 2rem;
  color: #6c757d;

  i {
    font-size: 3rem;
    margin-bottom: 1.5rem;
    color: #dee2e6;
  }

  p {
    margin: 0;
    font-size: 1.1rem;
  }
}

.loading-state i {
  color: #3291a1;
}

/* Sales Table */
.sales-table {
  .sales-header {
    display: grid;
    grid-template-columns: 2fr 2fr 80px;
    gap: 1rem;
    padding: 1.25rem 1rem;
    background: #f8f9fa;
    border-radius: 12px;
    margin-bottom: 1rem;

    .header-cell {
      font-weight: 600;
      color: #495057;
      font-size: 0.9rem;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }
  }

  .sales-row {
    display: grid;
    grid-template-columns: 2fr 2fr 80px;
    gap: 1rem;
    padding: 1.25rem 1rem;
    background: white;
    border: 1px solid #e9ecef;
    border-radius: 12px;
    margin-bottom: 0.75rem;
    transition: all 0.3s ease;

    &:hover {
      background: linear-gradient(135deg, rgba(50, 145, 161, 0.03) 0%, rgba(44, 125, 140, 0.03) 100%);
      border-color: rgba(50, 145, 161, 0.2);
      transform: translateY(-2px);
      box-shadow: 0 4px 12px rgba(50, 145, 161, 0.1);
    }

    .row-cell {
      display: flex;
      flex-direction: column;
      justify-content: center;
    }

    .client-info {
      font-weight: 500;
      color: #2c3e50;
      font-size: 1rem;
    }

    .destination {
      color: #495057;
      font-weight: 500;
    }

    .actions {
      justify-content: center;

      .view-btn {
        background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
        border: none;
        color: white;
        width: 36px;
        height: 36px;
        border-radius: 8px;
        transition: all 0.3s ease;

        &:hover {
          transform: translateY(-2px);
          box-shadow: 0 6px 16px rgba(50, 145, 161, 0.3);
          background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
        }
      }
    }
  }
}

/* Responsive Design */
@media (max-width: 768px) {
  .card-header {
    padding: 1.5rem;
  }

  .card-icon {
    font-size: 1.5rem;
  }

  .card-title {
    font-size: 1.25rem;
  }

  .card-body {
    padding: 1.5rem;
  }

  .loading-state,
  .empty-state {
    padding: 2rem 1rem;

    i {
      font-size: 2.5rem;
    }

    p {
      font-size: 1rem;
    }
  }

  .sales-table {
    .sales-header {
      display: none;
    }

    .sales-row {
      grid-template-columns: 1fr;
      gap: 0.75rem;
      padding: 1.5rem;

      .row-cell {
        padding: 0.5rem 0;

        &::before {
          content: attr(data-label);
          font-weight: 600;
          color: #3291a1;
          margin-right: 0.5rem;
          font-size: 0.85rem;
        }
      }

      .client-info::before { content: "Cliente: "; }
      .destination::before { content: "Destino: "; }
      .actions::before { content: ""; }

      .actions {
        justify-content: flex-start;
        margin-top: 0.5rem;
      }
    }
  }
}
</style>