<template>
  <AccordionCard icon="pi-list" title="Planes invitados">
    <div class="card-body">
      <div v-if="isLoading" class="loading-state">
        <i class="pi pi-spinner pi-spin"></i>
        <p>Cargando planes...</p>
      </div>

      <div v-else-if="!rows.length" class="empty-state">
        <i class="pi pi-inbox"></i>
        <p>No hay planes invitados aún</p>
      </div>

      <div v-else class="sales-table">
        <div class="sales-header">
          <div class="header-cell">Cliente</div>
          <div class="header-cell">Destino</div>
          <div class="header-cell">Vigencia</div>
          <div class="header-cell">Invitación</div>
        </div>

        <div v-for="row in rows" :key="row.id" class="sales-row">
          <div class="row-cell client-info">{{ row.client_display }}</div>
          <div class="row-cell destination">{{ row.destination }}</div>
          <div class="row-cell">{{ row.dates }}</div>
          <div class="row-cell">
            <span :class="['status-badge', row.accepted ? 'accepted' : 'pending']">
              {{ row.accepted ? 'Aceptada' : 'Pendiente' }}
            </span>
          </div>
        </div>
      </div>
    </div>
  </AccordionCard>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import AccordionCard from '@/js/components/common/AccordionCard.vue'
import api from '@/js/services/api'

const isLoading = ref(true)
const invoices = ref([])

const formatDate = (dateStr) => {
  if (!dateStr) return '?'
  return new Date(dateStr).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: 'numeric' })
}

const rows = computed(() =>
  invoices.value.map(invoice => ({
    id: invoice.id,
    client_display: invoice.plan?.user_email || 'Email no disponible',
    destination: invoice.plan?.city?.name || 'No especificado',
    dates: invoice.plan
      ? `${formatDate(invoice.plan.starting_at)} — ${formatDate(invoice.plan.ending_at)}`
      : '—',
    accepted: !!invoice.plan?.active,
  }))
)

onMounted(async () => {
  try {
    const response = await api.getHostInvoices()
    invoices.value = response.data.data
  } catch (error) {
    console.error('Error loading host invoices:', error)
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

  &.accepted {
    background: rgba(34, 197, 94, 0.1);
    color: #16a34a;
  }

  &.pending {
    background: rgba(234, 179, 8, 0.1);
    color: #ca8a04;
  }
}

.sales-table {
  padding: 2rem;

  .sales-header {
    display: grid;
    grid-template-columns: 2fr 2fr 2fr 1fr;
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
    grid-template-columns: 2fr 2fr 2fr 1fr;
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
    }

    .client-info {
      font-weight: 500;
      color: #2c3e50;
    }

    .destination {
      font-weight: 500;
    }
  }
}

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
        padding: 0.25rem 0;
        &.client-info::before { content: "Cliente: "; font-weight: 600; color: #3291a1; }
        &.destination::before { content: "Destino: "; font-weight: 600; color: #3291a1; }
      }
    }
  }
}
</style>
