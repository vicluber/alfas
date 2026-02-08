<template>
  <div v-if="showCredit" class="nav-item">
    <button
      class="nav-button credit-button"
      :class="{ 'has-credit': hasCredit }"
      :disabled="isRequesting"
      @click="handleWithdrawalRequest"
      aria-live="polite"
    >
      <i class="pi pi-wallet"></i>
      <span class="nav-label">
        Credito {{ formattedCredit }}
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
  return userStore.isLoggedIn && (userStore.role === 'agency_user' || userStore.role === 'business_user');
});

const hasCredit = computed(() => {
  const available = Number(creditData.value?.available_credit || 0);
  return available > 0;
});

const formattedCredit = computed(() => {
  const available = Number(creditData.value?.available_credit || 0);
  return `$${available.toFixed(2)}`;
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

  confirm.require({
    message: `¿Deseas solicitar el retiro de tu crédito disponible (${formattedCredit.value})?`,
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
        toast.add({
          severity: 'success',
          summary: 'Solicitud Enviada',
          detail: response.data.message || 'Tu solicitud de retiro ha sido enviada.',
          life: 5000
        });
      } catch (error) {
        console.error('Failed to request withdrawal:', error);
        toast.add({
          severity: 'error',
          summary: 'Error',
          detail: error.response?.data?.message || 'No se pudo enviar la solicitud. Por favor intenta nuevamente.',
          life: 5000
        });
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
// Base nav-button styles (inherited from TopNavbar)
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
</style>
