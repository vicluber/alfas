<template>
  <div class="service-card">
    <div class="card-header">
      <div class="card-header-content">
        <i class="pi pi-money-bill card-icon"></i>
      </div>
    </div>
    <div class="card-body">
      <div class="service-content">
        <div class="service-info">
          
          <!-- Credit Summary -->
          <div class="credit-summary" v-if="creditData">
            <div class="credit-item">
              <div class="credit-label">Disponible</div>
              <div class="credit-value available">${{ formatCurrency(creditData.available_credit) }}</div>
            </div>
            <div class="credit-divider"></div>
            <div class="credit-item">
              <div class="credit-label">En Proceso</div>
              <div class="credit-value requested" :class="{ 'has-request': creditData.requested_amount > 0 }">
                ${{ formatCurrency(creditData.requested_amount) }}
              </div>
              <div v-if="creditData.requested_amount > 0" class="request-status">
                <i class="pi pi-clock"></i>
                <span>Solicitud pendiente</span>
              </div>
            </div>
            <div class="credit-divider"></div>
            <div class="credit-item">
              <div class="credit-label">Retirado</div>
              <div class="credit-value withdrawn">${{ formatCurrency(creditData.total_withdrawn) }}</div>
            </div>
          </div>

          <!--
            TODO: FEATURE TO IMPLEMENT - Credit Details & Cash Out

            Buttons removed: "Ver Detalles" and "Solicitar Retiro"
            These features require implementation of:
            1. Cash out/withdrawal system
            2. Withdrawal history tracking
            3. Payment processing integration

            Current credit summary shows available balance from revenue distributions.
          -->
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import { useToast } from 'primevue/usetoast';
import api from '@/js/services/api';

const toast = useToast();
const isLoading = ref(false);
const creditData = ref(null);

const formatCurrency = (amount) => {
  return Number(amount || 0).toFixed(2);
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

onMounted(() => {
  loadCreditData();
});
</script>

<style lang="scss" scoped>
.service-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.15);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  margin-bottom: 2rem;
}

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
    background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="credit-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1.5" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23credit-pattern)"/></svg>');
    opacity: 0.3;
  }
}

.card-header-content {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  justify-content: center;
}

.card-icon {
  font-size: 1.5rem;
  color: #ffd700;
  text-shadow: 0 4px 20px rgba(255, 215, 0, 0.3);
}

.card-body {
  padding: 2rem;
}

.service-content {
  display: flex;
  flex-direction: column;
}

.service-info {
  flex: 1;
}

.credit-summary {
  display: flex;
  justify-content: space-around;
  align-items: center;
  gap: 2rem;
  padding: 2rem;
  background: linear-gradient(135deg, rgba(50, 145, 161, 0.05) 0%, rgba(44, 125, 140, 0.05) 100%);
  border-radius: 16px;
  border: 2px solid rgba(50, 145, 161, 0.1);
}

.credit-item {
  text-align: center;
  flex: 1;
}

.credit-divider {
  width: 2px;
  height: 60px;
  background: linear-gradient(to bottom, transparent, rgba(50, 145, 161, 0.3), transparent);
}

.credit-label {
  font-size: 1rem;
  font-weight: 600;
  color: #6c757d;
  margin-bottom: 0.75rem;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.credit-value {
  font-size: 2.5rem;
  font-weight: 800;
  color: #3291a1;
  text-shadow: 0 2px 10px rgba(50, 145, 161, 0.2);
}

.credit-value.requested {
  color: #94a3b8;
}

.credit-value.requested.has-request {
  color: #f59e0b;
  text-shadow: 0 2px 10px rgba(245, 158, 11, 0.2);
}

.request-status {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  margin-top: 0.5rem;
  font-size: 0.875rem;
  color: #f59e0b;
  font-weight: 600;
}

.request-status i {
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% {
    opacity: 1;
  }
  50% {
    opacity: 0.5;
  }
}

@media (max-width: 768px) {
  .card-header {
    padding: 1.5rem;
  }

  .card-icon {
    font-size: 2rem;
  }

  .card-body {
    padding: 1.5rem;
  }

  .credit-summary {
    padding: 1.5rem;
  }

  .credit-value {
    font-size: 2rem;
  }
}
</style>