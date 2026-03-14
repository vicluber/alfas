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
              :value="filteredPeople"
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

              <Column class="w-24 text-end">
                <template #body="{ data }">
                  <div class="table-actions">
                    <Button
                      v-if="data.has_withdrawal_request"
                      icon="pi pi-file-edit"
                      @click="reviewWithdrawal(data)"
                      severity="info"
                      rounded
                      class="table-action-btn"
                      v-tooltip.top="'Revisar solicitud'"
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

  <!-- Transfer Reference Dialog -->
  <Dialog
    v-model:visible="showTransferReferenceDialog"
    header="Número de comprobante"
    :draggable="false"
    :modal="true"
    :style="{ width: '30rem' }"
  >
    <div class="transfer-reference-content">
      <p>Ingresá el número de comprobante de la transferencia realizada. Este número será enviado al usuario por email.</p>
      <InputText
        v-model="transferReference"
        placeholder="Ej: 0000123456789"
        class="w-full mt-3"
        autofocus
      />
    </div>
    <template #footer>
      <Button
        label="Cancelar"
        icon="pi pi-times"
        @click="showTransferReferenceDialog = false; transferReference = ''"
        severity="secondary"
        outlined
      />
      <Button
        label="Aceptar"
        icon="pi pi-check"
        @click="markAsTransferred"
        severity="success"
        :loading="isMarking"
        :disabled="!transferReference.trim()"
      />
    </template>
  </Dialog>

  <!-- Review Withdrawal Modal -->
  <Dialog
    v-model:visible="showReviewDialog"
    header="Revisar Solicitud de Retiro"
    :draggable="false"
    :modal="true"
    :style="{ width: '50rem' }"
  >
    <div v-if="reviewData" class="review-content">
      <!-- Person Info -->
      <div class="person-info-section">
        <h4>Información del Usuario</h4>
        <div class="info-grid">
          <div class="info-item">
            <span class="info-label">Nombre:</span>
            <span class="info-value">{{ reviewData.person.name }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">Email:</span>
            <span class="info-value">{{ reviewData.person.email }}</span>
          </div>
          <div class="info-item" v-if="reviewData.person.business_name">
            <span class="info-label">Negocio:</span>
            <span class="info-value">{{ reviewData.person.business_name }}</span>
          </div>
          <div class="info-item" v-if="reviewData.person.agency_name">
            <span class="info-label">Agencia:</span>
            <span class="info-value">{{ reviewData.person.agency_name }}</span>
          </div>
          <div class="info-item mp-alias-item">
            <span class="info-label">Alias MercadoPago:</span>
            <span class="info-value mp-alias" v-if="reviewData.person.mp_alias">
              {{ reviewData.person.mp_alias }}
            </span>
            <span class="info-value text-muted" v-else>
              No configurado
            </span>
          </div>
        </div>
      </div>

      <!-- Distributions Ledger -->
      <div class="ledger-section">
        <h4>Distribuciones a Procesar</h4>
        <div class="ledger-table">
          <table>
            <thead>
              <tr>
                <th>Fecha</th>
                <th>Factura</th>
                <th>Rol</th>
                <th class="text-right">Monto</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="dist in reviewData.distributions" :key="dist.id">
                <td>{{ dist.created_at }}</td>
                <td>{{ dist.invoice_number }}</td>
                <td>
                  <Tag :value="getRoleLabel(dist.receiver_role)" severity="secondary" />
                </td>
                <td class="text-right amount-cell">${{ formatCurrency(dist.amount) }}</td>
              </tr>
            </tbody>
            <tfoot>
              <tr class="total-row">
                <td colspan="3" class="text-right"><strong>Total a Transferir:</strong></td>
                <td class="text-right total-amount">${{ formatCurrency(reviewData.total_amount) }}</td>
              </tr>
            </tfoot>
          </table>
        </div>
        <div class="distribution-summary">
          <i class="pi pi-info-circle"></i>
          <span>{{ reviewData.distribution_count }} distribución(es) serán marcadas como procesadas</span>
        </div>
      </div>

      <!-- Actions -->
      <div class="dialog-actions">
        <Button
          label="Cancelar"
          icon="pi pi-times"
          @click="showReviewDialog = false"
          severity="secondary"
          outlined
        />
        <Button
          label="Marcar como Transferido"
          icon="pi pi-check-circle"
          @click="showTransferReferenceDialog = true"
          severity="success"
          outlined
          :loading="isMarking"
        />
        <Button
          label="Transferir a CBU"
          icon="pi pi-send"
          @click="confirmApproval"
          severity="success"
          :loading="isApproving"
        />
      </div>
    </div>
  </Dialog>
</template>

<script setup>
import { Button, Column, DataTable, Tag, InputText, Dialog } from 'primevue';
import { onMounted, ref, computed } from 'vue';
import { useToast } from 'primevue/usetoast';
import { useRouter } from 'vue-router';
import api from '../../../services/api';

const toast = useToast();
const router = useRouter();

const people = ref([]);
const loading = ref(false);
const searchQuery = ref('');
const showReviewDialog = ref(false);
const showTransferReferenceDialog = ref(false);
const transferReference = ref('');
const reviewData = ref(null);
const isApproving = ref(false);
const isMarking = ref(false);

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

const reviewWithdrawal = async (person) => {
  try {
    const response = await api.getWithdrawalRequestDetails(person.id);
    reviewData.value = response.data.data;
    showReviewDialog.value = true;
  } catch (error) {
    console.error('Failed to load withdrawal request details:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudieron cargar los detalles de la solicitud',
      life: 3000
    });
  }
};

const markAsTransferred = async () => {
  if (!reviewData.value || !transferReference.value.trim()) return;

  isMarking.value = true;
  try {
    await api.markWithdrawalAsTransferred(reviewData.value.person.id, transferReference.value.trim());

    toast.add({
      severity: 'success',
      summary: 'Transferencia Completada',
      detail: 'Las distribuciones han sido marcadas como procesadas y se notificó al usuario.',
      life: 3000
    });

    showTransferReferenceDialog.value = false;
    showReviewDialog.value = false;
    reviewData.value = null;
    transferReference.value = '';

    await loadPeople();
  } catch (error) {
    console.error('Failed to mark as transferred:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: error.response?.data?.message || 'No se pudo marcar como transferido',
      life: 3000
    });
  } finally {
    isMarking.value = false;
  }
};

const confirmApproval = async () => {
  if (!reviewData.value) return;

  isApproving.value = true;
  try {
    // TODO: Implement automatic MercadoPago Money Out transfer
    // This will use MercadoPago API to transfer money to user's bank account (CBU/CVU)

    toast.add({
      severity: 'info',
      summary: 'Función no implementada',
      detail: 'La transferencia automática aún no está disponible. Usa "Marcar como Transferido"',
      life: 5000
    });
  } catch (error) {
    console.error('Failed to trigger transfer:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo disparar la transferencia',
      life: 3000
    });
  } finally {
    isApproving.value = false;
  }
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

// Review Dialog Styles
.review-content {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.person-info-section {
  h4 {
    margin: 0 0 1rem 0;
    color: #1e293b;
    font-size: 1.1rem;
    font-weight: 600;
  }
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 1rem;
}

.info-item {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.info-label {
  font-size: 0.875rem;
  color: #64748b;
  font-weight: 500;
}

.info-value {
  font-size: 1rem;
  color: #1e293b;
  font-weight: 600;

  &.mp-alias {
    color: #3291a1;
    font-family: monospace;
    font-size: 1.1rem;
    padding: 0.25rem 0.5rem;
    background: #f0f9ff;
    border-radius: 4px;
    border: 1px solid #bae6fd;
  }
}

.ledger-section {
  h4 {
    margin: 0 0 1rem 0;
    color: #1e293b;
    font-size: 1.1rem;
    font-weight: 600;
  }
}

.ledger-table {
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  overflow: hidden;

  table {
    width: 100%;
    border-collapse: collapse;
    font-size: 0.95rem;

    thead {
      background: #f1f5f9;

      th {
        padding: 0.75rem 1rem;
        text-align: left;
        font-weight: 600;
        color: #475569;
        border-bottom: 2px solid #cbd5e1;

        &.text-right {
          text-align: right;
        }
      }
    }

    tbody {
      tr {
        border-bottom: 1px solid #e2e8f0;

        &:last-child {
          border-bottom: none;
        }

        &:hover {
          background: #f8fafc;
        }

        td {
          padding: 0.75rem 1rem;
          color: #334155;

          &.text-right {
            text-align: right;
          }
        }
      }
    }

    tfoot {
      background: #f8fafc;
      border-top: 2px solid #cbd5e1;

      .total-row {
        td {
          padding: 1rem;
          font-weight: 600;
          color: #1e293b;

          &.text-right {
            text-align: right;
          }
        }

        .total-amount {
          font-size: 1.25rem;
          color: #3291a1;
        }
      }
    }
  }
}

.amount-cell {
  font-weight: 600;
  color: #22c55e;
}

.distribution-summary {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1rem;
  background: #f0f9ff;
  border: 1px solid #bae6fd;
  border-radius: 6px;
  margin-top: 0.75rem;
  font-size: 0.9rem;
  color: #0c4a6e;

  i {
    color: #0ea5e9;
  }
}

.transfer-reference-content {
  p {
    color: #475569;
    margin: 0;
    line-height: 1.5;
  }
}

.w-full {
  width: 100%;
}

.mt-3 {
  margin-top: 0.75rem;
}

.dialog-actions {
  display: flex;
  justify-content: flex-end;
  gap: 0.75rem;
  padding-top: 1rem;
  border-top: 1px solid #e2e8f0;
}
</style>
