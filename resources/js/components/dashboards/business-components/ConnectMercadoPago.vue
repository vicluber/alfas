<template>
  <div class="mercadopago-connection-card">
    <Card>
      <template #header>
        <div class="card-header-content">
          <i class="pi pi-credit-card"></i>
          <h3>Conexión MercadoPago</h3>
        </div>
      </template>

      <template #content>
        <!-- Loading state -->
        <div v-if="loading" class="loading-state">
          <ProgressSpinner style="width: 50px; height: 50px" />
          <p>Cargando estado de conexión...</p>
        </div>

        <!-- Connected state -->
        <div v-else-if="isConnected" class="connected-state">
          <Message severity="success" :closable="false">
            <div class="success-message-content">
              <i class="pi pi-check-circle"></i>
              <span>MercadoPago conectado exitosamente</span>
            </div>
          </Message>

          <div class="connection-details">
            <div class="detail-item">
              <span class="detail-label">Usuario ID:</span>
              <span class="detail-value">{{ status.mp_user_id }}</span>
            </div>
            <div class="detail-item" v-if="status.expires_at">
              <span class="detail-label">Token expira:</span>
              <span class="detail-value">{{ formatDate(status.expires_at) }}</span>
            </div>
          </div>

          <div class="connection-info">
            <InlineMessage severity="info" class="info-message">
              Con MercadoPago conectado, tus clientes pueden pagarte directamente.
              La plataforma recibe solo su comisión automáticamente.
            </InlineMessage>
          </div>

          <Button
            label="Desconectar MercadoPago"
            icon="pi pi-times"
            severity="secondary"
            outlined
            @click="confirmDisconnect"
            :loading="disconnecting"
          />
        </div>

        <!-- Not connected state -->
        <div v-else class="not-connected-state">
          <Message severity="warn" :closable="false">
            <div class="warning-message-content">
              <i class="pi pi-exclamation-triangle"></i>
              <span>MercadoPago no conectado</span>
            </div>
          </Message>

          <div class="connection-benefits">
            <h4>Beneficios de conectar MercadoPago:</h4>
            <ul>
              <li>
                <i class="pi pi-check"></i>
                Recibe pagos directamente en tu cuenta
              </li>
              <li>
                <i class="pi pi-check"></i>
                Cobros automáticos sin intermediarios
              </li>
              <li>
                <i class="pi pi-check"></i>
                La plataforma solo cobra su comisión
              </li>
              <li>
                <i class="pi pi-check"></i>
                Total seguridad con OAuth de MercadoPago
              </li>
            </ul>
          </div>

          <Button
            label="Conectar con MercadoPago"
            icon="pi pi-link"
            @click="connectMercadoPago"
            :loading="connecting"
            class="connect-button"
          />

          <InlineMessage severity="info" class="info-message">
            Al conectar, serás redirigido a MercadoPago para autorizar la conexión de forma segura.
          </InlineMessage>
        </div>
      </template>
    </Card>

    <!-- Disconnect confirmation dialog -->
    <Dialog
      v-model:visible="showDisconnectDialog"
      modal
      header="Confirmar desconexión"
      :style="{ width: '450px' }"
    >
      <div class="disconnect-dialog-content">
        <i class="pi pi-exclamation-triangle" style="font-size: 3rem; color: var(--orange-500)"></i>
        <p>
          ¿Estás seguro que deseas desconectar tu cuenta de MercadoPago?
        </p>
        <p class="warning-text">
          Si desconectas, tus clientes no podrán pagarte hasta que vuelvas a conectar.
        </p>
      </div>

      <template #footer>
        <Button
          label="Cancelar"
          icon="pi pi-times"
          text
          @click="showDisconnectDialog = false"
        />
        <Button
          label="Sí, desconectar"
          icon="pi pi-check"
          severity="danger"
          @click="disconnectMercadoPago"
          :loading="disconnecting"
        />
      </template>
    </Dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import { useToast } from 'primevue/usetoast';
import api from '@/js/services/api';
import Card from 'primevue/card';
import Button from 'primevue/button';
import Message from 'primevue/message';
import InlineMessage from 'primevue/inlinemessage';
import Dialog from 'primevue/dialog';
import ProgressSpinner from 'primevue/progressspinner';

const router = useRouter();
const route = useRoute();
const toast = useToast();

const loading = ref(true);
const connecting = ref(false);
const disconnecting = ref(false);
const isConnected = ref(false);
const status = ref({});
const showDisconnectDialog = ref(false);

// Load connection status
const loadStatus = async () => {
  loading.value = true;
  try {
    const { data } = await api.getMercadoPagoStatus();
    isConnected.value = data.connected;
    status.value = data;
  } catch (error) {
    console.error('Error loading MercadoPago status:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo cargar el estado de MercadoPago',
      life: 5000
    });
  } finally {
    loading.value = false;
  }
};

// Connect to MercadoPago
const connectMercadoPago = async () => {
  connecting.value = true;
  try {
    const { data } = await api.getMercadoPagoAuthUrl();
    // Redirect to MercadoPago authorization page
    window.location.href = data.auth_url;
  } catch (error) {
    console.error('Error connecting MercadoPago:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo generar la URL de autorización',
      life: 5000
    });
    connecting.value = false;
  }
};

// Show disconnect confirmation
const confirmDisconnect = () => {
  showDisconnectDialog.value = true;
};

// Disconnect MercadoPago
const disconnectMercadoPago = async () => {
  disconnecting.value = true;
  try {
    await api.disconnectMercadoPago();
    toast.add({
      severity: 'success',
      summary: 'Desconectado',
      detail: 'MercadoPago desconectado exitosamente',
      life: 5000
    });
    showDisconnectDialog.value = false;
    await loadStatus();
  } catch (error) {
    console.error('Error disconnecting MercadoPago:', error);
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo desconectar MercadoPago',
      life: 5000
    });
  } finally {
    disconnecting.value = false;
  }
};

// Format date
const formatDate = (dateString) => {
  if (!dateString) return 'N/A';
  const date = new Date(dateString);
  return date.toLocaleDateString('es-AR', {
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  });
};

// Check for OAuth callback status in URL
onMounted(async () => {
  await loadStatus();

  // Check if redirected back from MercadoPago
  const mpConnected = route.query.mp_connected;
  const mpError = route.query.mp_error;

  if (mpConnected === 'success') {
    toast.add({
      severity: 'success',
      summary: 'Conexión exitosa',
      detail: 'Tu cuenta de MercadoPago ha sido conectada correctamente',
      life: 5000
    });
    // Clean URL
    router.replace({ query: {} });
    await loadStatus();
  } else if (mpError) {
    let errorMessage = 'Ocurrió un error al conectar con MercadoPago';

    switch (mpError) {
      case 'cancelled':
        errorMessage = 'La autorización fue cancelada';
        break;
      case 'token_exchange_failed':
        errorMessage = 'Error al intercambiar el código de autorización';
        break;
      case 'session_expired':
        errorMessage = 'La sesión expiró, intenta nuevamente';
        break;
      case 'business_not_found':
        errorMessage = 'No se encontró el negocio';
        break;
      case 'processing_failed':
        errorMessage = 'Error al procesar la autorización';
        break;
    }

    toast.add({
      severity: 'error',
      summary: 'Error de conexión',
      detail: errorMessage,
      life: 7000
    });
    // Clean URL
    router.replace({ query: {} });
  }
});
</script>

<style scoped lang="scss">
.mercadopago-connection-card {
  max-width: 800px;
  margin: 0 auto;

  .card-header-content {
    display: flex;
    align-items: center;
    gap: 1rem;
    padding: 1.5rem;
    background: linear-gradient(135deg, #3291a1 0%, #2a7a87 100%);
    color: white;

    i {
      font-size: 2rem;
    }

    h3 {
      margin: 0;
      font-size: 1.5rem;
    }
  }

  .loading-state {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 1rem;
    padding: 2rem;
  }

  .connected-state,
  .not-connected-state {
    display: flex;
    flex-direction: column;
    gap: 1.5rem;
  }

  .success-message-content,
  .warning-message-content {
    display: flex;
    align-items: center;
    gap: 0.75rem;

    i {
      font-size: 1.25rem;
    }
  }

  .connection-details {
    background: #f8f9fa;
    border-radius: 8px;
    padding: 1rem;
    display: flex;
    flex-direction: column;
    gap: 0.75rem;

    .detail-item {
      display: flex;
      justify-content: space-between;
      align-items: center;

      .detail-label {
        font-weight: 600;
        color: #6c757d;
      }

      .detail-value {
        color: #212529;
        font-family: monospace;
      }
    }
  }

  .connection-info {
    margin-top: 0.5rem;
  }

  .connection-benefits {
    h4 {
      margin: 0 0 1rem 0;
      color: #3291a1;
    }

    ul {
      list-style: none;
      padding: 0;
      margin: 0;

      li {
        display: flex;
        align-items: center;
        gap: 0.75rem;
        padding: 0.5rem 0;

        i {
          color: #28a745;
          font-size: 1.1rem;
        }
      }
    }
  }

  .connect-button {
    background: linear-gradient(135deg, #3291a1 0%, #2a7a87 100%);
    border: none;
    padding: 0.75rem 2rem;
    font-size: 1.1rem;

    &:hover {
      background: linear-gradient(135deg, #2a7a87 0%, #236570 100%);
    }
  }

  .info-message {
    width: 100%;
  }

  .disconnect-dialog-content {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 1rem;
    text-align: center;
    padding: 1rem;

    p {
      margin: 0.5rem 0;
    }

    .warning-text {
      color: var(--orange-600);
      font-weight: 600;
    }
  }
}
</style>
