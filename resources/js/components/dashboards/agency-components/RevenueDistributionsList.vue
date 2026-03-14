<template>
  <div class="service-card distributions-list">
    <div class="card-header" @click="open = !open">
      <div class="card-header-content">
        <i class="pi pi-wallet card-icon"></i>
        <h3 class="card-title">Mis Distribuciones</h3>
      </div>
      <i :class="['pi', open ? 'pi-chevron-up' : 'pi-chevron-down', 'chevron']"></i>
    </div>
    <Transition name="slide">
      <div class="card-body" v-show="open">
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
            <div class="row-cell">
              <span :class="['status-badge', row.status]">
                {{ row.statusLabel }}
              </span>
            </div>
            <div class="row-cell date">
              {{ row.date }}
            </div>
          </div>
        </div>
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRevenueDistributionStore } from '@/js/stores/revenueDistribution'

const store = useRevenueDistributionStore()
const isLoading = ref(true)
const open = ref(false)

const INVOICE_TYPE_LABELS = {
  agency_plan_sale: 'Venta de plan',
  host_plan_sale: 'Plan de hospedaje',
  direct_plan_purchase: 'Compra directa',
  marketplace_product_purchase: 'Compra marketplace',
  local_product_purchase: 'Compra local',
  platform_marketplace_sale: 'Venta plataforma',
}

const STATUS_LABELS = {
  pending: 'Pendiente',
  processed: 'Procesado',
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
.service-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.15);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
}

.card-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  padding: 2rem;
  position: relative;
  overflow: hidden;
  cursor: pointer;
  user-select: none;
  display: flex;
  align-items: center;
  justify-content: space-between;

  &::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0; bottom: 0;
    background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="dist-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1.5" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23dist-pattern)"/></svg>');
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

.chevron {
  position: relative;
  z-index: 1;
  color: white;
  font-size: 1rem;
  transition: transform 0.2s ease;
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

.card-body {
  padding: 2rem;
}

.slide-enter-active,
.slide-leave-active {
  transition: max-height 0.3s ease, opacity 0.3s ease;
  overflow: hidden;
  max-height: 2000px;
}

.slide-enter-from,
.slide-leave-to {
  max-height: 0;
  opacity: 0;
}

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

.status-badge {
  display: inline-block;
  padding: 0.25rem 0.75rem;
  border-radius: 20px;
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
  .card-header {
    padding: 1.5rem;
  }

  .card-title {
    font-size: 1.25rem;
  }

  .card-body {
    padding: 1.5rem;
  }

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
