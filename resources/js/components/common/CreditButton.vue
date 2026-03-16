<template>
  <div v-if="showCredit" class="nav-item">
    <button
      class="nav-button credit-button"
      :class="{
        'has-credit': hasCredit,
        'has-request': hasWithdrawalRequest
      }"
      :disabled="isRequesting"
      @click="handleWithdrawalRequest"
      aria-live="polite"
      v-tooltip.bottom="tooltipMessage"
    >
      <i class="pi pi-wallet"></i>
      <span class="nav-label">
        <span class="credit-word">Credito </span>{{ formattedCredit }}
      </span>
    </button>
  </div>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue';
import { useUserStore } from '@/js/stores/user';
import { useToast } from 'primevue/usetoast';
import { useConfirm } from 'primevue/useconfirm';
import api from '@/js/services/api';

const userStore = useUserStore();
const toast = useToast();
const confirm = useConfirm();
const creditData = ref(null);
const creditLoading = ref(false);
const isRequesting = ref(false);

const showCredit = computed(() => {
  return userStore.isLoggedIn && (userStore.role === 'agency_user' || userStore.role === 'business_user' || userStore.role === 'host_user');
});

const hasCredit = computed(() => {
  const available = Number(creditData.value?.available_credit || 0);
  return available > 0;
});

const hasWithdrawalRequest = computed(() => {
  const requested = Number(creditData.value?.requested_amount || 0);
  return requested > 0;
});

const formattedCredit = computed(() => {
  const available = Number(creditData.value?.available_credit || 0);
  return `$${available.toFixed(2)}`;
});

const formattedRequestedAmount = computed(() => {
  const requested = Number(creditData.value?.requested_amount || 0);
  return `$${requested.toFixed(2)}`;
});

const tooltipMessage = computed(() => {
  if (hasWithdrawalRequest.value) {
    return `Retiro en proceso: ${formattedRequestedAmount.value}`;
  }
  return null;
});

const loadCredits = async () => {
  if (!showCredit.value || creditLoading.value) return;
  creditLoading.value = true;
  try {
    const response = await api.getCredits();
    creditData.value = response.data.data;
  } catch (error) {
    console.error('Failed to load credits for navbar:', error);
  } finally {
    creditLoading.value = false;
  }
};

const handleWithdrawalRequest = () => {
  if (isRequesting.value) return;

  // If user already has a withdrawal request, show info message
  if (hasWithdrawalRequest.value) {
    toast.add({
      severity: 'info',
      summary: 'Solicitud Pendiente',
      detail: `Tu solicitud de retiro por ${formattedRequestedAmount.value} está pendiente de aprobación.`,
      life: 5000
    });
    return;
  }

  // If no credit available, show warning
  if (!hasCredit.value) {
    toast.add({
      severity: 'warn',
      summary: 'Sin Crédito',
      detail: 'No tienes crédito disponible para retirar.',
      life: 3000
    });
    return;
  }

  // Show confirmation dialog
  confirm.require({
    message: `¿Deseas solicitar el retiro de tu crédito disponible (${formattedCredit.value})? Tu solicitud será revisada para su aprobación.`,
    header: 'Solicitar Retiro de Crédito',
    icon: 'pi pi-wallet',
    rejectLabel: 'Cancelar',
    acceptLabel: 'Solicitar Retiro',
    rejectClass: 'p-button-secondary p-button-outlined',
    acceptClass: 'p-button-success',
    accept: async () => {
      isRequesting.value = true;
      try {
        const response = await api.requestCreditWithdrawal();

        // Reload credit data to update UI
        await loadCredits();

        toast.add({
          severity: 'success',
          summary: 'Solicitud Enviada',
          detail: response.data.message || 'Tu solicitud de retiro ha sido enviada.',
          life: 5000
        });
      } catch (error) {
        console.error('Failed to request withdrawal:', error);

        // Check if it's the "already has request" error - show as info instead
        const errorMessage = error.response?.data?.message || '';
        if (errorMessage.includes('solicitud de retiro pendiente')) {
          toast.add({
            severity: 'info',
            summary: 'Retiro en Proceso',
            detail: errorMessage,
            life: 5000
          });
          // Reload to update UI
          await loadCredits();
        } else {
          toast.add({
            severity: 'error',
            summary: 'Error',
            detail: errorMessage || 'No se pudo enviar la solicitud. Por favor intenta nuevamente.',
            life: 5000
          });
        }
      } finally {
        isRequesting.value = false;
      }
    }
  });
};

// Clear credit data on logout (exported for parent)
const clearCredit = () => {
  creditData.value = null;
};

defineExpose({
  clearCredit
});

onMounted(() => {
  loadCredits();
});

watch(
  () => [userStore.role, userStore.isLoggedIn],
  () => {
    creditData.value = null;
    loadCredits();
  }
);
</script>

<style lang="scss" scoped>
.nav-button {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1rem;
  background: rgba(255, 255, 255, 0.1);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 12px;
  color: white;
  font-size: 0.9rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
  text-decoration: none;
  backdrop-filter: blur(10px);
}

.nav-button i {
  font-size: 1.1rem;
  transition: all 0.3s ease;
}

.nav-label {
  font-weight: 600;
  white-space: nowrap;
}

// Credit button specific styles
.credit-button {
  cursor: pointer;
  background: rgba(255, 255, 255, 0.18);
  border-color: rgba(255, 255, 255, 0.3);
}

.credit-button:hover {
  background: rgba(255, 255, 255, 0.25);
  border-color: rgba(255, 255, 255, 0.4);
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
}

.credit-button:disabled {
  cursor: not-allowed;
  opacity: 0.6;
}

// Green background when has credit
.credit-button.has-credit {
  background: rgba(34, 197, 94, 0.3);
  border-color: rgba(34, 197, 94, 0.5);
  box-shadow: 0 4px 20px rgba(34, 197, 94, 0.2);
}

.credit-button.has-credit:hover {
  background: rgba(34, 197, 94, 0.4);
  border-color: rgba(34, 197, 94, 0.6);
  box-shadow: 0 8px 25px rgba(34, 197, 94, 0.3);
}

.credit-button.has-credit i {
  color: #22c55e;
  text-shadow: 0 0 10px rgba(34, 197, 94, 0.5);
}

// Orange background when has withdrawal request
.credit-button.has-request {
  background: rgba(245, 158, 11, 0.3);
  border-color: rgba(245, 158, 11, 0.5);
  box-shadow: 0 4px 20px rgba(245, 158, 11, 0.2);
}

.credit-button.has-request:hover {
  background: rgba(245, 158, 11, 0.4);
  border-color: rgba(245, 158, 11, 0.6);
  box-shadow: 0 8px 25px rgba(245, 158, 11, 0.3);
}

.credit-button.has-request i {
  color: #f59e0b;
  text-shadow: 0 0 10px rgba(245, 158, 11, 0.5);
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% {
    opacity: 1;
  }
  50% {
    opacity: 0.6;
  }
}

@media (max-width: 550px) {
  .credit-word {
    display: none;
  }
}
</style>
