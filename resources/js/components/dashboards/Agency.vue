<template>
  <div class="agency-dashboard-container">
    <div class="agency-background">
      <div class="agency-content">
        
        <!-- Header Section -->
        <div class="agency-header">
          <div class="header-content">
            <div class="header-icon">
              <i class="pi pi-briefcase"></i>
            </div>
            <h1 class="agency-title">Panel de Agencia</h1>
            <p class="agency-subtitle">Gestiona ventas, convenios y acuerdos de tu agencia de turismo</p>
          </div>
        </div>

        <!-- Main Content -->
        <div class="agency-main">
          
          <!-- Sales Section -->
          <div class="service-card">
            <div class="card-header">
              <div class="card-header-content">
                <i class="pi pi-shopping-cart card-icon"></i>
                <h3 class="card-title">Gestión de Ventas</h3>
              </div>
            </div>
            <div class="card-body">
              <div class="service-content">
                <div class="service-info">
                  <p class="service-description">
                    Crea una nueva venta para un paquete de viaje. Completa los datos del cliente y del paquete, 
                    y registra la operación. La información será almacenada en el sistema.
                  </p>
                  <div class="service-actions">
                    <router-link to="/sales/create-sale" custom v-slot="{ navigate }">
                      <Button 
                        label="Registrar Venta" 
                        @click="navigate" 
                        icon="pi pi-plus"
                        class="action-btn primary-btn" 
                      />
                    </router-link>
                  </div>
                </div>
                <div class="search-section">
                  <h4 class="search-title">Buscar Venta</h4>
                  <SearchBar 
                    placeholder="Buscar venta por id o por apellido..."
                    :optionLabel="option => `${option.invoice_id}`"
                    :initialData="sales"
                    :onItemSelect="onSaleSelect"
                    class="modern-search"
                  />
                </div>
              </div>
            </div>
          </div>

          <!-- Agreements Section -->
          <div class="service-card">
            <div class="card-header">
              <div class="card-header-content">
                <i class="pi pi-file card-icon"></i>
                <h3 class="card-title">Convenios de Hospedaje</h3>
              </div>
            </div>
            <div class="card-body">
              <div class="service-content">
                <div class="service-info">
                  <p class="service-description">
                    Crea un nuevo convenio con un hospedaje. Completa los datos del establecimiento y los términos 
                    del acuerdo para recibir la bonificación correspondiente.
                  </p>
                  <div class="service-actions">
                    <router-link to="/sales/create-accommodation-agreement" custom v-slot="{ navigate }">
                      <Button 
                        label="Registrar Convenio" 
                        @click="navigate" 
                        icon="pi pi-file"
                        class="action-btn secondary-btn" 
                      />
                    </router-link>
                  </div>
                </div>
                <div class="search-section">
                  <h4 class="search-title">Buscar Convenio</h4>
                  <SearchBar 
                    placeholder="Buscar convenio por id o por comercio..."
                    :optionLabel="option => `${option.id} - ${option.business.name}`"
                    :initialData="aggreements"
                    :onItemSelect="onAgreementsSelect"
                    class="modern-search"
                  />
                </div>
              </div>
            </div>
          </div>

          <!-- Non-profit Agreements Section -->
          <div class="service-card">
            <div class="card-header">
              <div class="card-header-content">
                <i class="pi pi-heart card-icon"></i>
                <h3 class="card-title">Convenios Sin Fines de Lucro</h3>
              </div>
            </div>
            <div class="card-body">
              <div class="service-content">
                <div class="service-info">
                  <p class="service-description">
                    Crea convenios especiales con organizaciones sin fines de lucro. Estos acuerdos permiten 
                    ofrecer beneficios sociales y contribuir a causas importantes.
                  </p>
                  <div class="service-actions">
                    <router-link to="/sales/create-non-profitable-agreement" custom v-slot="{ navigate }">
                      <Button 
                        label="Convenio Sin Fines de Lucro" 
                        @click="navigate" 
                        icon="pi pi-heart"
                        class="action-btn nonprofit-btn" 
                      />
                    </router-link>
                  </div>
                </div>
                <div class="search-section">
                  <h4 class="search-title">Buscar Convenio Sin Fines de Lucro</h4>
                  <SearchBar 
                    placeholder="Buscar convenio por id o por comercio..."
                    :optionLabel="option => `${option.agreement_id} - ${option.business.name}`"
                    :initialData="aggreements"
                    :onItemSelect="onAgreementsSelect"
                    class="modern-search"
                  />
                </div>
              </div>
            </div>
          </div>

        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import SearchBar from '../common/SearchBar.vue';
import { useInvoiceStore } from '@/js/stores/invoice';
import { useAgreementStore } from '@/js/stores/agreement';
import { computed } from 'vue';
import { useRouter } from 'vue-router';

const router = useRouter();

const invoiceStore = useInvoiceStore();
const agreementStore = useAgreementStore();

const sales = computed(() => invoiceStore.invoices);
const aggreements = computed(() => agreementStore.agreements);

const onSaleSelect = (e) => {
  router.push(`/sale/details/${e.value.id}`);
};

const onAgreementsSelect = (e) => {
  router.push(`/agreement/details/${e.value.id}`);
};

</script>

<style lang="scss" scoped>
/* Main Container */
.agency-dashboard-container {
  min-height: 100vh;
  padding: 2rem;
}

/*.agency-background {
  min-height: calc(100vh - 4rem);
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  position: relative;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 20px 60px rgba(50, 145, 161, 0.2);
}

.agency-background::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="agency-pattern" width="50" height="50" patternUnits="userSpaceOnUse"><circle cx="25" cy="25" r="2" fill="rgba(255,255,255,0.1)"/><circle cx="10" cy="10" r="1" fill="rgba(255,255,255,0.05)"/><circle cx="40" cy="15" r="1.5" fill="rgba(255,255,255,0.08)"/></pattern></defs><rect width="100" height="100" fill="url(%23agency-pattern)"/></svg>');
  opacity: 0.3;
}*/

.agency-content {
  position: relative;
  z-index: 1;
  padding: 3rem;
  height: 100%;
}

/* Header Section */
.agency-header {
  text-align: center;
  color: white;
  margin-bottom: 3rem;
  animation: fadeInUp 0.8s ease-out;
}

.header-content {
  max-width: 600px;
  margin: 0 auto;
}

.header-icon {
  font-size: 4rem;
  color: $highlight-primary;
  margin-bottom: 1.5rem;
  text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
  animation: brandPulse 3s ease-in-out infinite;
}

.agency-title {
  font-size: 2.5rem;
  font-weight: 800;
  margin-bottom: 1rem;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  line-height: 1.2;
}

.agency-subtitle {
  font-size: 1.2rem;
  opacity: 0.9;
  line-height: 1.6;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Main Content */
.agency-main {
  display: grid;
  grid-template-columns: 1fr;
  gap: 2rem;
  max-width: 1200px;
  margin: 0 auto;
}

/* Service Cards */
.service-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  transition: all 0.4s ease;
  animation: slideInUp 0.8s ease-out;
}

.service-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 20px 60px rgba(50, 145, 161, 0.2);
}

.service-card:nth-child(2) {
  animation-delay: 0.2s;
}

.service-card:nth-child(3) {
  animation-delay: 0.4s;
}

/* Card Headers */
.card-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  position: relative;
  overflow: hidden;
  padding: 1.5rem 2rem;
}

.card-header::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="card-pattern" width="30" height="30" patternUnits="userSpaceOnUse"><circle cx="15" cy="15" r="1.5" fill="rgba(255,255,255,0.1)"/><circle cx="5" cy="5" r="0.8" fill="rgba(255,255,255,0.05)"/></pattern></defs><rect width="100" height="100" fill="url(%23card-pattern)"/></svg>');
  opacity: 0.3;
}

.card-header-content {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  gap: 1rem;
}

.card-icon {
  font-size: 1.5rem;
  color: $highlight-primary;
  text-shadow: 0 2px 10px rgba($highlight-primary, 0.3);
}

.card-title {
  font-size: 1.3rem;
  font-weight: 700;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Card Body */
.card-body {
  padding: 2rem;
}

.service-content {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 2rem;
  align-items: start;
}

.service-info {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.service-description {
  color: #495057;
  line-height: 1.6;
  margin: 0;
  font-size: 1rem;
}

.service-actions {
  display: flex;
  gap: 1rem;
}

.search-section {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.search-title {
  font-size: 1.1rem;
  font-weight: 600;
  color: #2c3e50;
  margin: 0;
}

/* Button Styling */
:deep(.action-btn) {
  border: none;
  border-radius: 12px;
  padding: 1rem 1.5rem;
  font-weight: 600;
  font-size: 0.95rem;
  transition: all 0.3s ease;
  text-transform: none;
  letter-spacing: 0.5px;
  min-width: 200px;
}

:deep(.primary-btn) {
  background: linear-gradient(135deg, $highlight-primary 0%, $highlight-secondary 100%);
  color: white;
  box-shadow: 0 6px 20px rgba($highlight-primary, 0.3);
}

:deep(.primary-btn:hover) {
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba($highlight-primary, 0.4);
  background: linear-gradient(135deg, $highlight-secondary 0%, $highlight-primary 100%);
}

:deep(.secondary-btn) {
  background: linear-gradient(135deg, $brand-primary 0%, $brand-secondary 100%);
  color: white;
  box-shadow: 0 6px 20px rgba($brand-primary, 0.3);
}

:deep(.secondary-btn:hover) {
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba($brand-primary, 0.4);
  background: linear-gradient(135deg, $brand-secondary 0%, $brand-primary 100%);
}

:deep(.nonprofit-btn) {
  background: linear-gradient(135deg, #e74c3c 0%, #f1948a 100%);
  color: white;
  box-shadow: 0 6px 20px rgba(231, 76, 60, 0.3);
}

:deep(.nonprofit-btn:hover) {
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba(231, 76, 60, 0.4);
  background: linear-gradient(135deg, #f1948a 0%, #e74c3c 100%);
}

:deep(.action-btn:active) {
  transform: translateY(0);
}

/* Search Bar Styling */
:deep(.modern-search) {
  width: 100%;
}

:deep(.modern-search .p-autocomplete) {
  width: 100%;
}

:deep(.modern-search .p-inputtext) {
  width: 100%;
  padding: 1rem 1.25rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

:deep(.modern-search .p-inputtext:focus) {
  outline: none;
  border-color: $brand-primary;
  box-shadow: 0 0 0 3px rgba($brand-primary, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

:deep(.modern-search .p-inputtext:hover) {
  border-color: rgba($brand-primary, 0.5);
}

/* Animations */
@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes slideInUp {
  from {
    opacity: 0;
    transform: translateY(50px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes brandPulse {
  0%, 100% { 
    transform: scale(1); 
    text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
  }
  50% { 
    transform: scale(1.05); 
    text-shadow: 0 6px 25px rgba($highlight-primary, 0.5);
  }
}

/* Responsive Design */
@media (max-width: 1024px) {
  .service-content {
    grid-template-columns: 1fr;
    gap: 1.5rem;
  }
  
  .agency-content {
    padding: 2rem;
  }
}

@media (max-width: 768px) {
  .agency-dashboard-container {
    padding: 1rem;
  }
  
  .agency-content {
    padding: 1.5rem;
  }
  
  .agency-title {
    font-size: 2rem;
  }
  
  .agency-subtitle {
    font-size: 1rem;
  }
  
  .header-icon {
    font-size: 3rem;
  }
  
  .card-body {
    padding: 1.5rem;
  }
  
  .card-header {
    padding: 1.25rem 1.5rem;
  }
  
  .service-content {
    grid-template-columns: 1fr;
    gap: 1.5rem;
  }
  
  :deep(.action-btn) {
    min-width: 100%;
  }
}

@media (max-width: 480px) {
  .agency-title {
    font-size: 1.8rem;
  }
  
  .header-icon {
    font-size: 2.5rem;
  }
  
  .card-body {
    padding: 1rem;
  }
  
  .service-content {
    gap: 1rem;
  }
}
</style>