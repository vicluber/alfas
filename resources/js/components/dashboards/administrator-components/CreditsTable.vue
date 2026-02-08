<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      <div class="dashboard-body">

        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-wallet"></i>
            <h3>Gestión de Créditos</h3>
          </div>
          <div class="modern-card-body">

            <!-- Search Section -->
            <div class="search-section">
              <div class="p-inputgroup">
                <span class="p-inputgroup-addon">
                  <i class="pi pi-search"></i>
                </span>
                <InputText
                  v-model="searchQuery"
                  placeholder="Buscar por nombre, email o ID..."
                  class="search-input"
                />
              </div>
            </div>

            <!-- Credits Table -->
            <DataTable
              :value="sortedPeople"
              paginator
              :rows="15"
              :rowsPerPageOptions="[15, 30, 50]"
              tableStyle="min-width: 50rem"
              :loading="loading"
            >
              <Column field="id" header="ID" sortable></Column>

              <Column header="Nombre" sortable field="last_name">
                <template #body="{ data }">
                  {{ data.last_name }} {{ data.first_name }}
                </template>
              </Column>

              <Column field="email" header="Email" sortable></Column>

              <Column field="role" header="Rol" sortable>
                <template #body="{ data }">
                  <Tag v-if="data.role" :value="getRoleLabel(data.role)" :severity="getRoleSeverity(data.role)" />
                  <span v-else class="text-muted">Sin usuario</span>
                </template>
              </Column>

              <Column header="Negocio/Agencia">
                <template #body="{ data }">
                  <span v-if="data.business_name">{{ data.business_name }}</span>
                  <span v-else-if="data.agency_name">{{ data.agency_name }}</span>
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column field="has_withdrawal_request" header="Estado Retiro" sortable>
                <template #body="{ data }">
                  <Tag
                    v-if="data.has_withdrawal_request"
                    value="Retiro Solicitado"
                    severity="warning"
                    icon="pi pi-exclamation-triangle"
                  />
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column field="available_credit" header="Crédito Disponible" sortable>
                <template #body="{ data }">
                  <span :class="getCreditClass(data.available_credit)">
                    ${{ formatCurrency(data.available_credit) }}
                  </span>
                </template>
              </Column>

              <Column field="requested_amount" header="Monto Solicitado" sortable>
                <template #body="{ data }">
                  <span v-if="data.has_withdrawal_request" class="requested-amount">
                    ${{ formatCurrency(data.requested_amount) }}
                  </span>
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column field="total_withdrawn" header="Total Retirado" sortable>
                <template #body="{ data }">
                  ${{ formatCurrency(data.total_withdrawn) }}
                </template>
              </Column>

              <Column field="total_credit" header="Total Acumulado" sortable>
                <template #body="{ data }">
                  <strong>${{ formatCurrency(data.total_credit) }}</strong>
                </template>
              </Column>

              <Column class="w-24 text-end">
                <template #body="{ data }">
                  <div class="table-actions">
                    <Button
                      v-if="data.has_withdrawal_request"
                      icon="pi pi-check"
                      @click="approveWithdrawal(data)"
                      severity="success"
                      rounded
                      class="table-action-btn"
                      v-tooltip.top="'Aprobar retiro'"
                    />
                    <Button
                      icon="pi pi-search"
                      @click="viewDetails(data)"
                      severity="secondary"
                      rounded
                      class="table-action-btn"
                      v-tooltip.top="'Ver detalles'"
                    />
                  </div>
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
import { Button, Column, DataTable, Tag, InputText } from 'primevue';
import { onMounted, ref, computed } from 'vue';
import { useToast } from 'primevue/usetoast';
import { useRouter } from 'vue-router';
import api from '../../../services/api';

const toast = useToast();
const router = useRouter();

const people = ref([]);
const loading = ref(false);
const searchQuery = ref('');

const roleLabels = {
  'admin': 'Admin',
  'agency_user': 'Agencia',
  'business_user': 'Negocio',
  'host_user': 'Host',
  'client': 'Cliente',
  'external_user': 'Externo'
};

const getRoleLabel = (role) => {
  return roleLabels[role] || role;
};

const getRoleSeverity = (role) => {
  const severities = {
    'admin': 'danger',
    'agency_user': 'info',
    'business_user': 'success',
    'host_user': 'warning',
    'client': 'secondary',
    'external_user': 'contrast'
  };
  return severities[role] || 'secondary';
};

const getCreditClass = (credit) => {
  if (credit > 1000) return 'credit-high';
  if (credit > 100) return 'credit-medium';
  if (credit > 0) return 'credit-low';
  return 'credit-none';
};

const formatCurrency = (value) => {
  return Number(value || 0).toFixed(2);
};

const filteredPeople = computed(() => {
  if (!searchQuery.value) return people.value;

  const query = searchQuery.value.toLowerCase();
  return people.value.filter(person => {
    const fullName = `${person.first_name} ${person.last_name}`.toLowerCase();
    const email = (person.email || '').toLowerCase();
    const id = person.id.toString();
    const businessName = (person.business_name || '').toLowerCase();
    const agencyName = (person.agency_name || '').toLowerCase();

    return fullName.includes(query) ||
           email.includes(query) ||
           id.includes(query) ||
           businessName.includes(query) ||
           agencyName.includes(query);
  });
});

// Sort people: withdrawal requests first, then by total credit descending
const sortedPeople = computed(() => {
  return [...filteredPeople.value].sort((a, b) => {
    // First priority: withdrawal requests at top
    if (a.has_withdrawal_request && !b.has_withdrawal_request) return -1;
    if (!a.has_withdrawal_request && b.has_withdrawal_request) return 1;

    // Second priority: sort by total credit (highest first)
    return b.total_credit - a.total_credit;
  });
});

const loadPeople = async () => {
  loading.value = true;
  try {
    const response = await api.getAllPeopleCredits();
    people.value = response.data.data;
  } catch (error) {
    console.error('Failed to load credits:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudieron cargar los créditos',
      life: 3000
    });
  } finally {
    loading.value = false;
  }
};

const viewDetails = (person) => {
  // For now, just show a toast - later can navigate to details page
  toast.add({
    severity: 'info',
    summary: 'Ver Detalles',
    detail: `Detalles de ${person.first_name} ${person.last_name} - Funcionalidad en desarrollo`,
    life: 3000
  });
};

const approveWithdrawal = (person) => {
  // Placeholder for approve functionality
  toast.add({
    severity: 'info',
    summary: 'Aprobar Retiro',
    detail: `Aprobar retiro de $${formatCurrency(person.requested_amount)} para ${person.first_name} ${person.last_name} - Funcionalidad en desarrollo`,
    life: 3000
  });
};

onMounted(() => {
  loadPeople();
});
</script>

<style lang="scss" scoped>
.search-section {
  margin-bottom: 1.5rem;
}

.search-input {
  width: 100%;
}

.credit-high {
  color: #22c55e;
  font-weight: 600;
}

.credit-medium {
  color: #3b82f6;
  font-weight: 600;
}

.credit-low {
  color: #eab308;
  font-weight: 600;
}

.credit-none {
  color: #94a3b8;
}

.requested-amount {
  color: #f59e0b;
  font-weight: 600;
}

.text-muted {
  color: #94a3b8;
  font-style: italic;
}

.table-actions {
  display: flex;
  gap: 0.5rem;
  justify-content: flex-end;
}

.table-action-btn {
  width: 2.5rem;
  height: 2.5rem;
}
</style>
