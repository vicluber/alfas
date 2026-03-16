<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-chart-line"></i>
          </div>
          <h1 class="dashboard-title">Distribución de Ingresos</h1>
          <p class="dashboard-subtitle">Tabla de solo lectura para revisar los splits generados por el sistema</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        <div class="modern-card">
          <div class="modern-card-header align-items-start">
            <div class="header-left">
              <i class="pi pi-table"></i>
              <h3>Registros de distribución</h3>
              <p class="card-description">Últimos {{ distributions.length }} registros (ordenados por fecha de creación)</p>
            </div>
            <div class="header-actions">
              <div class="badge-chip success">
                Procesadas: {{ stats.processed }}
              </div>
              <div class="badge-chip warning">
                Pendientes: {{ stats.pending }}
              </div>
              <div class="badge-chip info">
                Fallidas: {{ stats.failed }}
              </div>
              <Button
                icon="pi pi-refresh"
                label="Actualizar"
                class="btn-secondary"
                @click="loadDistributions"
                :loading="isLoading"
              />
            </div>
          </div>

          <div class="modern-card-body">
            <div class="filters-row">
              <span class="p-input-icon-left search-input">
                <i class="pi pi-search" />
                <InputText
                  v-model="globalFilter"
                  placeholder="Buscar por factura, receptor o estado..."
                />
              </span>
              <Dropdown
                v-model="selectedStatus"
                :options="statusOptions"
                optionLabel="label"
                optionValue="value"
                placeholder="Estado"
                class="status-filter"
              />
            </div>

            <DataTable
              :value="filteredDistributions"
              paginator
              :rows="15"
              :rowsPerPageOptions="[15, 30]"
              :loading="isLoading"
              tableStyle="min-width: 70rem"
            >
              <Column field="id" header="ID" style="width: 80px" sortable />

              <Column field="invoice_number" header="Factura" sortable>
                <template #body="{ data }">
                  <div class="cell-stack">
                    <span class="bold">#{{ data.invoice_number || data.invoice_id }}</span>
                    <small class="muted">{{ getInvoiceTypeLabel(data.invoice_type) || 'S/D' }}</small>
                  </div>
                </template>
              </Column>

              <Column field="receiver_name" header="Receptor" sortable>
                <template #body="{ data }">
                  <div class="cell-stack">
                    <span class="bold">{{ data.receiver_name }}</span>
                    <Tag
                      :value="getReceiverRoleLabel(data.receiver_role)"
                      :severity="receiverSeverity(data.receiver_role)"
                    />
                  </div>
                </template>
              </Column>

              <Column field="percentage" header="% Asignado" sortable>
                <template #body="{ data }">
                  {{ formatPercentage(data.percentage) }}
                </template>
              </Column>

              <Column field="amount" header="Monto" sortable>
                <template #body="{ data }">
                  {{ formatCurrency(data.amount) }}
                </template>
              </Column>

              <Column header="Regla">
                <template #body="{ data }">
                  <div class="cell-stack" v-if="data.rule">
                    <span class="bold">{{ getAmountSourceLabel(data.rule.amount_source) }}</span>
                    <small class="muted">
                      {{ getInvoiceTypeLabel(data.rule.invoice_type) }} • {{ getReceiverRoleLabel(data.rule.receiver_role) }}
                      <span v-if="data.rule.alfa_module?.name"> • {{ data.rule.alfa_module.name }}</span>
                    </small>
                  </div>
                  <span v-else class="muted">S/D</span>
                </template>
              </Column>

              <Column field="status" header="Estado" sortable>
                <template #body="{ data }">
                  <Tag
                    :value="statusLabel(data.status)"
                    :severity="statusSeverity(data.status)"
                  />
                </template>
              </Column>

              <Column header="Procesado">
                <template #body="{ data }">
                  <div class="cell-stack">
                    <span>{{ formatDate(data.processed_at) }}</span>
                    <small class="muted">Creado: {{ formatDate(data.created_at) }}</small>
                  </div>
                </template>
              </Column>

              <Column header="Retiro">
                <template #body="{ data }">
                  <span>{{ formatDate(data.withdrawn_at) }}</span>
                </template>
              </Column>
            </DataTable>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue';
import Button from 'primevue/button';
import Column from 'primevue/column';
import DataTable from 'primevue/datatable';
import Dropdown from 'primevue/dropdown';
import InputText from 'primevue/inputtext';
import Tag from 'primevue/tag';
import api from '@/js/services/api';
import { useToast } from 'primevue/usetoast';

const toast = useToast();
const distributions = ref([]);
const isLoading = ref(false);
const globalFilter = ref('');
const selectedStatus = ref(null);

const statusOptions = [
  { label: 'Todos', value: null },
  { label: 'Pendiente', value: 'pending' },
  { label: 'Procesado', value: 'processed' },
  { label: 'Fallido', value: 'failed' },
];

const stats = computed(() => ({
  total: Array.isArray(distributions.value) ? distributions.value.length : 0,
  pending: Array.isArray(distributions.value) ? distributions.value.filter((d) => d.status === 'pending').length : 0,
  processed: Array.isArray(distributions.value) ? distributions.value.filter((d) => d.status === 'processed').length : 0,
  failed: Array.isArray(distributions.value) ? distributions.value.filter((d) => d.status === 'failed').length : 0,
}));

const filteredDistributions = computed(() => {
  const term = (globalFilter.value || '').toLowerCase();
  const list = Array.isArray(distributions.value) ? distributions.value : [];

  return list.filter((distribution) => {
    const statusMatch = selectedStatus.value ? distribution.status === selectedStatus.value : true;
    const textMatch = term
      ? [
          distribution.invoice_number,
          distribution.invoice_type,
          distribution.receiver_name,
          distribution.receiver_role,
          distribution.status,
          distribution.rule?.amount_source,
        ]
          .filter(Boolean)
          .some((field) => String(field).toLowerCase().includes(term))
      : true;

    return statusMatch && textMatch;
  });
});

const receiverSeverity = (role) => {
  switch (role) {
    case 'platform':
      return 'info';
    case 'business':
      return 'success';
    case 'agent':
      return 'warning';
    case 'reseller':
      return 'secondary';
    default:
      return 'secondary';
  }
};

const statusSeverity = (status) => {
  switch (status) {
    case 'processed':
      return 'success';
    case 'pending':
      return 'warning';
    case 'failed':
      return 'danger';
    default:
      return 'secondary';
  }
};

const statusLabel = (status) => {
  switch (status) {
    case 'processed':
      return 'Procesado';
    case 'pending':
      return 'Pendiente';
    case 'failed':
      return 'Fallido';
    default:
      return status || 'S/D';
  }
};

// ════════════════════════════════════════════════════════════════════════════════
// ⚠️  TRANSLATION FUNCTIONS - TEMPORARY SOLUTION FOR DISPLAYING BACKEND VALUES  ⚠️
// ════════════════════════════════════════════════════════════════════════════════
// These functions translate raw backend enum values to user-friendly Spanish labels
// TODO: REFACTOR THIS LATER - These should ideally come from the backend or be
// handled by a proper i18n system, not hardcoded here.
// ════════════════════════════════════════════════════════════════════════════════

const getAmountSourceLabel = (source) => {
  const sourceMap = {
    'total_paid': 'Total Pagado',
    'business_expected_price': 'Precio Esperado del Negocio',
    'platform_markup_amount': 'Sobrecargo de Alfas',
    'subtotal': 'Subtotal',
    'tax_amount': 'Impuestos',
    'business_discount_amount': 'Descuento del Negocio',
    'original_price': 'Precio Original'
  };
  return sourceMap[source] || source || 'S/D';
};

const getReceiverRoleLabel = (role) => {
  const roleMap = {
    'platform': 'Alfas',
    'business': 'Negocios',
    'agent': 'Agente',
    'reseller': 'Revendedor',
    'host': 'Locatario (Hotel/Hostel/Airbnb)'
  };
  return roleMap[role] || role;
};

const getInvoiceTypeLabel = (type) => {
  const typeMap = {
    'direct_plan_purchase': 'Compra Plan Directa',
    'local_product_purchase': 'Compra Producto Local',
    'agency_plan_sale': 'Venta Plan Agente',
    'marketplace_product_purchase': 'Compra Rincón de Descuentos (Plan Invitado)',
    'platform_marketplace_sale': 'Compra Rincón de Descuentos (Plan Directo)',
    'host_plan_sale': 'Venta Plan Host'
  };
  return typeMap[type] || type;
};

// ════════════════════════════════════════════════════════════════════════════════
// ⚠️  END OF TRANSLATION FUNCTIONS - REMEMBER TO REFACTOR THIS LATER  ⚠️
// ════════════════════════════════════════════════════════════════════════════════

const formatCurrency = (value) => {
  if (value === undefined || value === null) return '-';
  return new Intl.NumberFormat('es-AR', {
    style: 'currency',
    currency: 'ARS',
    minimumFractionDigits: 2,
  }).format(Number(value));
};

const formatPercentage = (value) => `${Number(value ?? 0).toFixed(2)}%`;

const formatDate = (value) => {
  if (!value) return '-';
  return new Date(value).toLocaleString('es-AR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });
};

const loadDistributions = async () => {
  isLoading.value = true;
  try {
    const response = await api.getRevenueDistributions();
    const payload = response.data;
    // Handle common shapes: { data: [...] } or already an array
    if (Array.isArray(payload)) {
      distributions.value = payload;
    } else if (Array.isArray(payload?.data)) {
      distributions.value = payload.data;
    } else if (Array.isArray(payload?.data?.data)) {
      distributions.value = payload.data.data;
    } else {
      distributions.value = [];
    }
  } catch (error) {
    console.error('Error cargando distribuciones:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudieron cargar las distribuciones',
      life: 3000,
    });
  } finally {
    isLoading.value = false;
  }
};

onMounted(loadDistributions);
</script>

<style scoped>
.header-left h3 {
  margin: 0;
}

.header-left p {
  margin: 4px 0 0;
}

.header-actions {
  display: flex;
  gap: 8px;
  align-items: center;
  flex-wrap: wrap;
  justify-content: flex-end;
}

.badge-chip {
  padding: 8px 12px;
  border-radius: 12px;
  font-weight: 600;
  font-size: 12px;
  background: #eef4f7;
  border: 1px solid rgba(0,0,0,0.05);
}

.badge-chip.success {
  color: #0b8457;
  background: #eaf7f1;
}

.badge-chip.warning {
  color: #b26a00;
  background: #fff4e0;
}

.badge-chip.info {
  color: #1b6ec2;
  background: #e7f1fb;
}

.filters-row {
  display: flex;
  gap: 12px;
  align-items: center;
  margin-bottom: 16px;
  flex-wrap: wrap;
}

.search-input {
  width: 320px;
}

.status-filter {
  min-width: 180px;
}

.cell-stack {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.bold {
  font-weight: 700;
}

.muted {
  color: #6b7280;
  font-size: 12px;
}
</style>
