<template>
  <AccordionCard icon="pi-wallet" title="Mis Distribuciones">
    <div class="card-body">
      <div v-if="isLoading" class="loading-state">
        <i class="pi pi-spinner pi-spin"></i>
        <p>Cargando distribuciones...</p>
      </div>

      <div v-else-if="!rows.length" class="empty-state">
        <i class="pi pi-inbox"></i>
        <p>No hay distribuciones registradas aún</p>
      </div>

      <div v-else class="dist-table">
        <div class="dist-header">
          <div class="header-cell">Factura</div>
          <div class="header-cell">Tipo</div>
          <div class="header-cell">Monto</div>
          <div class="header-cell">Estado</div>
          <div class="header-cell">Fecha</div>
        </div>

        <div
          v-for="row in rows"
          :key="row.id"
          class="dist-row"
        >
          <div class="row-cell invoice-number">
            {{ row.invoiceNumber }}
          </div>
          <div class="row-cell invoice-type">
            {{ row.invoiceType }}
          </div>
          <div class="row-cell amount">
            {{ row.amount }}
          </div>
          <div class="row-cell status-cell">
            <span :class="['status-badge', row.status]">
              {{ row.statusLabel }}
            </span>
            <span v-if="row.withdrawnAt" class="withdrawn-date">({{ row.withdrawnAt }})</span>
          </div>
          <div class="row-cell date">
            {{ row.date }}
          </div>
        </div>
      </div>
    </div>
  </AccordionCard>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRevenueDistributionStore } from '@/js/stores/revenueDistribution'
import AccordionCard from '@/js/components/common/AccordionCard.vue'

const store = useRevenueDistributionStore()
const isLoading = ref(true)

const INVOICE_TYPE_LABELS = {
  agency_plan_sale: 'Venta de plan',
  host_plan_sale: 'Plan de hospedaje',
  direct_plan_purchase: 'Compra directa',
  marketplace_product_purchase: 'Compra rincón de descuentos',
  local_product_purchase: 'Compra local',
  platform_marketplace_sale: 'Venta plataforma',
}

const STATUS_LABELS = {
  pending: 'Pendiente',
  processed: 'Cobrado',
  failed: 'Fallido',
}

const formatDate = (dateStr) => {
  if (!dateStr) return '?'
  return new Date(dateStr).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: 'numeric' })
}

const formatAmount = (amount) => {
  if (amount == null) return '—'
  return `$ ${Number(amount).toFixed(2)}`
}

const rows = computed(() =>
  store.distributions.map(dist => ({
    id: dist.id,
    invoiceNumber: dist.invoice_number || `#${dist.invoice_id}`,
    invoiceType: INVOICE_TYPE_LABELS[dist.invoice_type] || dist.invoice_type || '—',
    amount: formatAmount(dist.amount),
    status: dist.status,
    statusLabel: STATUS_LABELS[dist.status] || dist.status,
    date: formatDate(dist.created_at),
    withdrawnAt: dist.withdrawn_at ? formatDate(dist.withdrawn_at) : null,
  }))
)

onMounted(async () => {
  try {
    await store.loadDistributions()
  } catch (error) {
    console.error('Error loading revenue distributions:', error)
  } finally {
    isLoading.value = false
  }
})
</script>

<style lang="scss" scoped>
.card-body {
  padding: 0;
}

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

.status-badge {
  display: inline-block;
  padding: 0.25rem 0.5rem;
  border-radius: 20px;
  align-self: flex-start;
  font-size: 0.8rem;
  font-weight: 600;

  &.pending {
    background: rgba(234, 179, 8, 0.1);
    color: #ca8a04;
  }

  &.processed {
    background: rgba(34, 197, 94, 0.1);
    color: #16a34a;
  }

  &.failed {
    background: rgba(239, 68, 68, 0.1);
    color: #dc2626;
  }
}

.dist-table {
  padding: 2rem;

  .dist-header {
    display: grid;
    grid-template-columns: 1.5fr 2fr 1.5fr 1.2fr 1.5fr;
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

  .dist-row {
    display: grid;
    grid-template-columns: 1.5fr 2fr 1.5fr 1.2fr 1.5fr;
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
      color: #495057;
      font-size: 0.95rem;
    }

    .withdrawn-date {
      font-size: 0.75rem;
      color: #6c757d;
    }

    .invoice-number {
      font-weight: 600;
      color: #2c3e50;
    }

    .amount {
      font-weight: 600;
      color: #16a34a;
    }
  }
}

@media (max-width: 768px) {
  .dist-table {
    .dist-header {
      display: none;
    }

    .dist-row {
      grid-template-columns: 1fr;
      gap: 0.75rem;
      padding: 1.5rem;

      .row-cell {
        padding: 0.25rem 0;

        &.invoice-number::before { content: "Factura: "; font-weight: 600; color: #3291a1; }
        &.invoice-type::before { content: "Tipo: "; font-weight: 600; color: #3291a1; }
        &.amount::before { content: "Monto: "; font-weight: 600; color: #3291a1; }
        &.date::before { content: "Fecha: "; font-weight: 600; color: #3291a1; }
      }
    }
  }
}
</style>
