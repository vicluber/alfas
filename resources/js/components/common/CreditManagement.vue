<template>
  <div class="service-card">
    <div class="card-header">
      <div class="card-header-content">
        <i class="pi pi-money-bill card-icon"></i>
        <h3 class="card-title">Gestión de Créditos</h3>
      </div>
    </div>
    <div class="card-body">
      <div class="service-content">
        <div class="service-info">
          <p class="service-description">
            Gestiona tus créditos acumulados por ventas y comisiones. Consulta tu saldo disponible, 
            historial de retiros y solicita transferencias de crédito.
          </p>
          
          <!-- Credit Summary -->
          <div class="credit-summary" v-if="creditData">
            <div class="credit-item">
              <div class="credit-label">Saldo Disponible</div>
              <div class="credit-value available">${{ formatCurrency(creditData.available_credit) }}</div>
            </div>
            <div class="credit-item">
              <div class="credit-label">Pendiente de Proceso</div>
              <div class="credit-value pending">${{ formatCurrency(creditData.pending_credit) }}</div>
            </div>
            <div class="credit-item">
              <div class="credit-label">Total Ganado</div>
              <div class="credit-value total">${{ formatCurrency(creditData.lifetime_earnings) }}</div>
            </div>
          </div>

          <div class="service-actions">
            <Button 
              label="Ver Detalles" 
              @click="showDetails" 
              icon="pi pi-eye"
              class="action-btn secondary-btn" 
              :disabled="isLoading"
            />
            <Button 
              label="Solicitar Retiro" 
              @click="showCashOutDialog" 
              icon="pi pi-send"
              class="action-btn primary-btn" 
              :disabled="isLoading || !creditData?.can_cash_out"
            />
          </div>
        </div>
      </div>
    </div>
  </div>

  <!-- Credit Details Dialog -->
  <Dialog 
    v-model:visible="detailsVisible" 
    header="Detalles de Créditos" 
    :style="{ width: '600px' }"
    modal
  >
    <div class="credit-details">
      <div class="detail-section">
        <h4>Resumen de Créditos</h4>
        <div class="detail-grid" v-if="creditData">
          <div class="detail-item">
            <span class="detail-label">Saldo Disponible:</span>
            <span class="detail-value">${{ formatCurrency(creditData.available_credit) }}</span>
          </div>
          <div class="detail-item">
            <span class="detail-label">Pendiente de Proceso:</span>
            <span class="detail-value">${{ formatCurrency(creditData.pending_credit) }}</span>
          </div>
          <div class="detail-item">
            <span class="detail-label">Total Retirado:</span>
            <span class="detail-value">${{ formatCurrency(creditData.total_withdrawn) }}</span>
          </div>
          <div class="detail-item">
            <span class="detail-label">Total Ganado:</span>
            <span class="detail-value">${{ formatCurrency(creditData.lifetime_earnings) }}</span>
          </div>
          <div class="detail-item">
            <span class="detail-label">Mínimo para Retiro:</span>
            <span class="detail-value">${{ formatCurrency(creditData.minimum_cash_out) }}</span>
          </div>
        </div>
      </div>

      <div class="detail-section" v-if="withdrawalHistory.length > 0">
        <h4>Historial de Retiros</h4>
        <div class="history-list">
          <div v-for="withdrawal in withdrawalHistory" :key="withdrawal.withdrawn_at" class="history-item">
            <div class="history-date">{{ formatDate(withdrawal.withdrawn_at) }}</div>
            <div class="history-amount">${{ formatCurrency(withdrawal.total_amount) }}</div>
            <div class="history-details">{{ withdrawal.distribution_count }} transacciones</div>
          </div>
        </div>
      </div>
    </div>
  </Dialog>

  <!-- Cash Out Dialog -->
  <Dialog 
    v-model:visible="cashOutVisible" 
    header="Solicitar Retiro de Crédito" 
    :style="{ width: '500px' }"
    modal
  >
    <div class="cash-out-form">
      <p class="cash-out-info">
        Saldo disponible: <strong>${{ formatCurrency(creditData?.available_credit || 0) }}</strong>
      </p>
      
      <div class="form-group">
        <label for="cashOutAmount">Monto a retirar:</label>
        <InputNumber 
          id="cashOutAmount"
          v-model="cashOutAmount" 
          mode="currency" 
          currency="USD" 
          locale="en-US"
          :min="creditData?.minimum_cash_out || 50"
          :max="creditData?.available_credit || 0"
          class="w-100"
        />
        <small class="form-text">
          Mínimo: ${{ formatCurrency(creditData?.minimum_cash_out || 50) }}
        </small>
      </div>

      <div class="form-actions">
        <Button 
          label="Cancelar" 
          @click="closeCashOutDialog" 
          severity="secondary" 
          class="me-2"
        />
        <Button 
          label="Solicitar Retiro" 
          @click="processCashOut" 
          :loading="isProcessing"
          :disabled="!isValidCashOutAmount"
        />
      </div>
    </div>
  </Dialog>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue';
import { Button, Dialog, InputNumber } from 'primevue';
import { useToast } from 'primevue/usetoast';
import api from '@/js/services/api';

const toast = useToast();
const isLoading = ref(false);
const isProcessing = ref(false);
const creditData = ref(null);
const withdrawalHistory = ref([]);
const detailsVisible = ref(false);
const cashOutVisible = ref(false);
const cashOutAmount = ref(0);

const isValidCashOutAmount = computed(() => {
  return cashOutAmount.value >= (creditData.value?.minimum_cash_out || 50) && 
         cashOutAmount.value <= (creditData.value?.available_credit || 0);
});

const formatCurrency = (amount) => {
  return Number(amount || 0).toFixed(2);
};

const formatDate = (dateString) => {
  return new Date(dateString).toLocaleDateString('es-ES', {
    year: 'numeric',
    month: 'long',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
};

const loadCreditData = async () => {
  isLoading.value = true;
  try {
    const response = await api.getCredits();
    creditData.value = response.data.data;
  } catch (error) {
    console.error('Error loading credit data:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo cargar la información de créditos',
      life: 3000,
    });
  } finally {
    isLoading.value = false;
  }
};

const loadWithdrawalHistory = async () => {
  try {
    const response = await api.getCreditHistory();
    withdrawalHistory.value = response.data.data;
  } catch (error) {
    console.error('Error loading withdrawal history:', error);
  }
};

const showDetails = async () => {
  detailsVisible.value = true;
  if (withdrawalHistory.value.length === 0) {
    await loadWithdrawalHistory();
  }
};

const showCashOutDialog = () => {
  cashOutAmount.value = creditData.value?.minimum_cash_out || 50;
  cashOutVisible.value = true;
};

const closeCashOutDialog = () => {
  cashOutVisible.value = false;
  cashOutAmount.value = 0;
};

const processCashOut = async () => {
  if (!isValidCashOutAmount.value) {
    toast.add({
      severity: 'warn',
      summary: 'Monto Inválido',
      detail: 'El monto debe estar entre el mínimo permitido y su saldo disponible',
      life: 3000,
    });
    return;
  }

  isProcessing.value = true;
  try {
    const response = await api.processCashOut(cashOutAmount.value);
    
    toast.add({
      severity: 'success',
      summary: 'Retiro Exitoso',
      detail: `Se ha procesado el retiro de $${formatCurrency(cashOutAmount.value)}`,
      life: 3000,
    });

    closeCashOutDialog();
    await loadCreditData(); // Refresh credit data
    await loadWithdrawalHistory(); // Refresh history if dialog is open
    
  } catch (error) {
    console.error('Error processing cash out:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: error.response?.data?.message || 'No se pudo procesar el retiro',
      life: 3000,
    });
  } finally {
    isProcessing.value = false;
  }
};

onMounted(() => {
  loadCreditData();
});
</script>

<style lang="scss" scoped>
.credit-summary {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 1rem;
  margin: 1.5rem 0;
  padding: 1.5rem;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.credit-item {
  text-align: center;
}

.credit-label {
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.8);
  margin-bottom: 0.5rem;
}

.credit-value {
  font-size: 1.5rem;
  font-weight: 700;
  color: white;
  
  &.available {
    color: #4ade80;
  }
  
  &.pending {
    color: #fbbf24;
  }
  
  &.total {
    color: #60a5fa;
  }
}

.credit-details {
  padding: 1rem 0;
}

.detail-section {
  margin-bottom: 2rem;
  
  h4 {
    margin-bottom: 1rem;
    color: #495057;
    font-weight: 600;
  }
}

.detail-grid {
  display: grid;
  grid-template-columns: 1fr;
  gap: 1rem;
}

.detail-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0.75rem;
  background: #f8f9fa;
  border-radius: 8px;
  border-left: 4px solid #3291a1;
}

.detail-label {
  font-weight: 600;
  color: #495057;
}

.detail-value {
  font-weight: 700;
  color: #3291a1;
}

.history-list {
  max-height: 300px;
  overflow-y: auto;
}

.history-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 1rem;
  border-bottom: 1px solid #e9ecef;
  
  &:last-child {
    border-bottom: none;
  }
}

.history-date {
  font-weight: 600;
  color: #495057;
}

.history-amount {
  font-weight: 700;
  color: #28a745;
  font-size: 1.1rem;
}

.history-details {
  color: #6c757d;
  font-size: 0.9rem;
}

.cash-out-form {
  padding: 1rem 0;
}

.cash-out-info {
  background: #e8f4f8;
  padding: 1rem;
  border-radius: 8px;
  margin-bottom: 1.5rem;
  color: #495057;
}

.form-group {
  margin-bottom: 1.5rem;
  
  label {
    display: block;
    margin-bottom: 0.5rem;
    font-weight: 600;
    color: #495057;
  }
  
  .form-text {
    display: block;
    margin-top: 0.5rem;
    color: #6c757d;
  }
}

.form-actions {
  display: flex;
  justify-content: flex-end;
  gap: 1rem;
  margin-top: 2rem;
}

@media (max-width: 768px) {
  .credit-summary {
    grid-template-columns: 1fr;
  }
  
  .history-item {
    flex-direction: column;
    align-items: flex-start;
    gap: 0.5rem;
  }
  
  .detail-item {
    flex-direction: column;
    align-items: flex-start;
    gap: 0.5rem;
  }
}
</style>