<template>

  <div class="settings-background">
    <div class="settings-content">
      <!--<div class="settings-header">
        <div class="header-content">
          <div class="header-icon">
            <i class="pi pi-user"></i>
          </div>
          <h1 class="settings-title">Configuración de Perfil</h1>
          <p class="settings-subtitle">Gestiona tu información personal y estado del plan</p>
        </div>
      </div>-->
      
      <div class="settings-body">
      
        <!-- User Information Section -->
        <div class="form-section">
          <div class="section-header">
            <i class="pi pi-id-card section-icon"></i>
            <h3 class="section-title">Información Personal</h3>
          </div>
          <div class="section-body">
            <div class="info-grid">
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-user"></i>
                  Nombre
                </div>
                <div class="info-value">{{ firstName || 'No especificado' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-user"></i>
                  Apellido
                </div>
                <div class="info-value">{{ lastName || 'No especificado' }}</div>
              </div>
              <div class="info-item full-width">
                <div class="info-label">
                  <i class="pi pi-envelope"></i>
                  Email
                </div>
                <div class="info-value">{{ email || 'No especificado' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-globe"></i>
                  Provincia
                </div>
                <div class="info-value">{{ stateName || 'No especificada' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-building"></i>
                  Ciudad
                </div>
                <div class="info-value">{{ cityName || 'No especificada' }}</div>
              </div>
            </div>
        </div>
      </div>

        <!-- Business Information Section -->
        <div v-if="hasBusiness" class="form-section">
          <div class="section-header">
            <i class="pi pi-briefcase section-icon"></i>
            <h3 class="section-title">Información del Negocio</h3>
          </div>
          <div class="section-body">
            <div class="info-grid">
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-building"></i>
                  Nombre del negocio
                </div>
                <div class="info-value">{{ businessName || 'No especificado' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-envelope"></i>
                  Email comercial
                </div>
                <div class="info-value">{{ businessCompanyEmail || 'No especificado' }}</div>
              </div>
              <div class="info-item full-width">
                <div class="info-label">
                  <i class="pi pi-map-marker"></i>
                  Dirección
                </div>
                <div class="info-value">{{ businessAddress || 'No especificada' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-globe"></i>
                  Provincia
                </div>
                <div class="info-value">{{ businessStateName || 'No especificada' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-building"></i>
                  Ciudad
                </div>
                <div class="info-value">{{ businessCityName || 'No especificada' }}</div>
              </div>
              <div v-if="businessNeighborhoodName" class="info-item">
                <div class="info-label">
                  <i class="pi pi-map"></i>
                  Barrio
                </div>
                <div class="info-value">{{ businessNeighborhoodName }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-id-card"></i>
                  CUIT/CUIL
                </div>
                <div class="info-value">{{ businessTaxNumber || 'No especificado' }}</div>
              </div>
            </div>
          </div>
        </div>

        <!-- Credit Summary Section -->
        <div v-if="showCredit" class="form-section">
          <div class="section-header">
            <i class="pi pi-wallet section-icon"></i>
            <h3 class="section-title">Créditos</h3>
          </div>
          <div class="section-body">
            <div class="info-grid credit-grid">
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-dollar"></i>
                  Disponible
                </div>
                <div class="info-value">
                  {{ formatCurrency(creditData?.available_credit) }}
                </div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-clock"></i>
                  En Proceso
                </div>
                <div class="info-value" :class="{ 'has-request': creditData?.requested_amount > 0 }">
                  {{ formatCurrency(creditData?.requested_amount) }}
                </div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-check-circle"></i>
                  Retirado
                </div>
                <div class="info-value">
                  {{ formatCurrency(creditData?.total_withdrawn) }}
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Agency Information Section -->
        <div v-if="hasAgency" class="form-section">
          <div class="section-header">
            <i class="pi pi-sitemap section-icon"></i>
            <h3 class="section-title">Información de la Agencia</h3>
          </div>
          <div class="section-body">
            <div class="info-grid">
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-building"></i>
                  Nombre de la agencia
                </div>
                <div class="info-value">{{ agencyName || 'No especificado' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-envelope"></i>
                  Email comercial
                </div>
                <div class="info-value">{{ agencyEmail || 'No especificado' }}</div>
              </div>
              <div class="info-item full-width">
                <div class="info-label">
                  <i class="pi pi-map-marker"></i>
                  Dirección
                </div>
                <div class="info-value">{{ agencyAddress || 'No especificada' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-globe"></i>
                  Provincia
                </div>
                <div class="info-value">{{ agencyStateName || 'No especificada' }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-building"></i>
                  Ciudad
                </div>
                <div class="info-value">{{ agencyCityName || 'No especificada' }}</div>
              </div>
              <div v-if="agencyNeighborhoodName" class="info-item">
                <div class="info-label">
                  <i class="pi pi-map"></i>
                  Barrio
                </div>
                <div class="info-value">{{ agencyNeighborhoodName }}</div>
              </div>
              <div class="info-item">
                <div class="info-label">
                  <i class="pi pi-id-card"></i>
                  CUIT/CUIL
                </div>
                <div class="info-value">{{ agencyTaxNumber || 'No especificado' }}</div>
              </div>
            </div>
          </div>
        </div>

        <!-- Client Plan Status Section (unified for all client users) -->
        <ClientPlanStatus v-if="userRole === 'client'" />

        <!-- Business Logo Section (only for business users) -->
        <BusinessUserSettings v-if="userRole === 'business_user'" />

        <!-- MercadoPago OAuth Connection (only for business users) -->
        <ConnectMercadoPago v-if="userRole === 'business_user'" variant="section" />
        
        <!-- Support Section (all users) -->
        <div class="form-section">
          <div class="section-header">
            <i class="pi pi-headphones section-icon"></i>
            <h3 class="section-title">Soporte</h3>
          </div>
          <div class="section-body">
            <div class="password-section">
              <div class="password-info">
                <p class="password-description">
                  ¿Necesitás ayuda? Contactanos a través de nuestro formulario de soporte.
                </p>
              </div>
              <div class="password-actions">
                <SupportButton />
              </div>
            </div>
          </div>
        </div>

        <!-- Password Change Section -->
        <div class="form-section">
          <div class="section-header">
            <i class="pi pi-lock section-icon"></i>
            <h3 class="section-title">Cambiar Contraseña</h3>
          </div>
          <div class="section-body">
            <div class="password-section">
              <div class="password-info">
                <p class="password-description">
                  Por seguridad, el cambio de contraseña se realiza mediante un enlace enviado a tu email.
                </p>
              </div>
              <div class="password-actions">
                <button
                  class="btn-primary change-password-btn"
                  type="button"
                  @click="sendPasswordResetEmail"
                  :disabled="passwordResetLoading"
                >
                  <i class="pi pi-spinner pi-spin" v-if="passwordResetLoading"></i>
                  <i class="pi pi-envelope" v-else></i>
                  <span>{{ passwordResetLoading ? 'Enviando...' : 'Cambiar Contraseña' }}</span>
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Logout + Delete Account Section -->
        <div class="form-section">
          <div class="section-header">
            <i class="pi pi-sign-out section-icon"></i>
            <h3 class="section-title">Cerrar Sesión</h3>
          </div>
          <div class="section-body">
            <div class="row g-3">
              <div class="col-6">
                <button class="btn-logout w-100" type="button" @click="logout">
                  <i class="pi pi-sign-out"></i>
                  <span>Cerrar Sesión</span>
                </button>
              </div>
              <div class="col-6">
                <button class="btn-delete-account w-100" type="button" @click="showDeleteDialog = true">
                  <i class="pi pi-trash"></i>
                  <span>Borrar Cuenta</span>
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Delete Account Dialog -->
        <Dialog
          v-model:visible="showDeleteDialog"
          header="Eliminar cuenta"
          :modal="true"
          :draggable="false"
          :style="{ width: '380px' }"
        >
          <div class="delete-dialog-body">
            <p class="delete-dialog-text">
              Para confirmar, ingresá tu contraseña. Tus datos serán eliminados en un plazo de <strong>30 días</strong>.
            </p>
            <InputText
              v-model="deletePassword"
              type="password"
              placeholder="Tu contraseña"
              class="w-100"
              @keyup.enter="confirmDeleteAccount"
            />
            <small v-if="deletePasswordError" class="delete-error">{{ deletePasswordError }}</small>
          </div>
          <template #footer>
            <Button label="Cancelar" severity="secondary" text @click="closeDeleteDialog" />
            <Button
              :label="deletingAccount ? 'Enviando...' : 'Confirmar'"
              :icon="deletingAccount ? 'pi pi-spin pi-spinner' : 'pi pi-trash'"
              :disabled="deletingAccount"
              severity="danger"
              @click="confirmDeleteAccount"
            />
          </template>
        </Dialog>
      </div>
    </div>
  </div>
</template>
<script setup>
import { useUserStore } from '../../stores/user'
import { usePeopleStore } from '../../stores/people'
import { useBusinessStore } from '../../stores/business'
import { storeToRefs } from 'pinia'
import { computed, onMounted, ref, watch } from 'vue'
import api from '../../services/api'
import { useToast } from 'primevue/usetoast'
import { useRouter } from 'vue-router'
import { Dialog, InputText, Button } from 'primevue'
import BusinessUserSettings from '@/js/components/dashboards/business-components/BusinessUserSettings.vue'
import ClientPlanStatus from '@/js/components/dashboards/client-components/ClientPlanStatus.vue'
import ConnectMercadoPago from '@/js/components/dashboards/business-components/ConnectMercadoPago.vue'
import SupportButton from '@/js/components/common/SupportButton.vue'

const router = useRouter();
const userStore = useUserStore();
const peopleStore = usePeopleStore();
const businessStore = useBusinessStore();

const { email, role: userRole } = storeToRefs(userStore);
const { firstName, lastName, cityName, stateName, businessId, agencyId, currentPerson } = storeToRefs(peopleStore);
const { currentBusiness, businessName, businessCompanyEmail, businessAddress, businessCityName, businessStateName, businessTaxNumber } = storeToRefs(businessStore);

const hasBusiness = computed(() => Boolean(businessId.value));
const hasAgency = computed(() => Boolean(agencyId.value));
const hasCreditAccess = computed(() => userRole.value === 'agency_user' || userRole.value === 'business_user');
const showCredit = computed(() => hasCreditAccess.value || hasBusiness.value || hasAgency.value);

const businessNeighborhoodName = computed(() => currentBusiness.value?.neighborhood?.name || '');

const agencyName = computed(() => currentPerson.value?.agency?.name || '');
const agencyEmail = computed(() => currentPerson.value?.agency?.company_email || '');
const agencyAddress = computed(() => currentPerson.value?.agency?.address || '');
const agencyTaxNumber = computed(() => currentPerson.value?.agency?.tax_number || '');
const agencyCityName = computed(() => currentPerson.value?.agency?.city?.name || '');
const agencyStateName = computed(() => currentPerson.value?.agency?.state?.name || '');
const agencyNeighborhoodName = computed(() => currentPerson.value?.agency?.neighborhood?.name || '');

const creditData = ref(null);
const creditLoading = ref(false);

const formatCurrency = (amount) => {
  const value = Number(amount || 0);
  return `$${value.toFixed(2)}`;
};

const loadCreditData = async () => {
  if (!hasCreditAccess.value || creditLoading.value) return;
  creditLoading.value = true;
  try {
    const response = await api.getCredits();
    creditData.value = response.data.data;
  } catch (error) {
    console.error('Error loading credit data:', error);
  } finally {
    creditLoading.value = false;
  }
};

// Password reset state
const passwordResetLoading = ref(false)
const toast = useToast()

const sendPasswordResetEmail = async () => {
  if (!email.value) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se encontró el email del usuario.',
      life: 3000,
    })
    return
  }

  passwordResetLoading.value = true
  try {
    await api.forgotPassword({ email: email.value })
    toast.add({
      severity: 'success',
      summary: 'Email enviado',
      detail: 'Se ha enviado un enlace para cambiar tu contraseña a tu email.',
      life: 5000,
    })
  } catch (error) {
    const message = error.response?.data?.message || 'Error al enviar el email. Por favor, inténtalo de nuevo.'
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: message,
      life: 3000,
    })
  } finally {
    passwordResetLoading.value = false
  }
}

// Delete account
const showDeleteDialog = ref(false)
const deletePassword = ref('')
const deletePasswordError = ref('')
const deletingAccount = ref(false)

const closeDeleteDialog = () => {
  showDeleteDialog.value = false
  deletePassword.value = ''
  deletePasswordError.value = ''
}

const confirmDeleteAccount = async () => {
  deletePasswordError.value = ''
  if (!deletePassword.value) {
    deletePasswordError.value = 'Ingresá tu contraseña.'
    return
  }
  deletingAccount.value = true
  try {
    await api.requestAccountDeletion({ password: deletePassword.value })
    closeDeleteDialog()
    toast.add({
      severity: 'info',
      summary: 'Solicitud recibida',
      detail: 'Tus datos serán eliminados dentro de los próximos 30 días. Te notificaremos cuando se complete.',
      life: 8000,
    })
  } catch (err) {
    deletePasswordError.value = err.response?.data?.message || 'Ocurrió un error. Intentá de nuevo.'
  } finally {
    deletingAccount.value = false
  }
}

const logout = async () => {
  try {
    await api.logout();
  } catch (error) {
    console.log(error);
  } finally {
    userStore.clearUser();
    document.cookie = "laravel_session=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/;";
    router.push('/login');
  }
};

onMounted(() => {
  loadCreditData();
});

watch(
  () => [userRole.value, businessId.value, agencyId.value],
  () => {
    creditData.value = null;
    loadCreditData();
  }
);

</script>

<style lang="scss" scoped>
@import '/resources/css/user-settings.scss';

.delete-dialog-body {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  padding: 0.5rem 0;
}

.delete-dialog-text {
  color: #495057;
  font-size: 0.95rem;
  line-height: 1.5;
  margin: 0;
}

.delete-error {
  color: #ef4444;
  font-size: 0.85rem;
}
</style>
