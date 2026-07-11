<template>
  <AccordionCard icon="pi-list" title="Planes invitados">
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
          <div class="header-cell">Vigencia</div>
          <div class="header-cell">Invitación</div>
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

          <div class="row-cell">
            {{ sale.dates }}
          </div>

          <div class="row-cell">
            <span :class="['status-badge', sale.status]">
              {{ statusLabels[sale.status] }}
            </span>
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
  </AccordionCard>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { Button } from 'primevue'
import { useInvoiceStore } from '@/js/stores/invoice'
import AccordionCard from '@/js/components/common/AccordionCard.vue'

const invoiceStore = useInvoiceStore()
const isLoading = ref(true)

const formatDate = (dateStr) => {
  if (!dateStr) return '?'
  return new Date(dateStr).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: 'numeric' })
}

const statusLabels = { active: 'Activa', expired: 'Expirada', pending: 'Pendiente' }

const now = Date.now()
const planStatus = (plan) => {
  if (plan?.active) return 'active'                                          // aceptada y vigente
  if (plan?.ending_at && new Date(plan.ending_at).getTime() < now) return 'expired' // vencida
  return 'pending'                                                          // aún no aceptada
}

const sales = computed(() => {
  return invoiceStore.invoices.map(invoice => ({
    id: invoice.id,
    client_display: invoice.plan?.user_email || 'Email no disponible',
    destination: invoice.plan?.city?.name || 'No especificado',
    dates: invoice.plan ? `${formatDate(invoice.plan.starting_at)} — ${formatDate(invoice.plan.ending_at)}` : '—',
    status: planStatus(invoice.plan),
  }))
})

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
.card-body {
  padding: 0;
}

/* Loading & Empty States */
.loading-state,
.empty-state {
  text-align: center;
  padding: 3rem 2rem;
  margin: 2rem;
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

/* Status Badge */
.status-badge {
  display: inline-block;
  padding: 0.25rem 0.75rem;
  border-radius: 20px;
  font-size: 0.8rem;
  font-weight: 600;

  &.active {
    background: rgba(34, 197, 94, 0.1);
    color: #16a34a;
  }

  &.pending {
    background: rgba(234, 179, 8, 0.1);
    color: #ca8a04;
  }

  &.expired {
    background: rgba(107, 114, 128, 0.12);
    color: #6b7280;
  }
}

/* Sales Table */
.sales-table {
  padding: 2rem;

  .sales-header {
    display: grid;
    grid-template-columns: 2fr 2fr 2fr 1fr 80px;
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
    grid-template-columns: 2fr 2fr 2fr 1fr 80px;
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
