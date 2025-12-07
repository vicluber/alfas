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
            <p class="agency-subtitle">Invitar planes, crear convenios y acuerdos de tu agencia con alojamientos e instituciones.</p>
          </div>
        </div>

        <!-- Main Content -->
        <div class="agency-main">
          
          <!-- Sales Section -->
          <div class="service-card">
            <div class="card-header">
              <div class="card-header-content">
                <i class="pi pi-user card-icon"></i>
                <h3 class="card-title">Invitar Planes</h3>
              </div>
            </div>
            <div class="card-body">
              <div class="service-content">
                <div class="service-info">
                  <p class="service-description">
                    Invita planes a tus clientes para registar ganancias de sus consumos en otros negocios o servicios.
                  </p>
                  <div class="service-actions">
                    <router-link to="/sales/create-sale" custom v-slot="{ navigate }">
                      <Button 
                        label="Invitar" 
                        @click="navigate" 
                        icon="pi pi-plus"
                        class="action-btn primary-btn" 
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Agreements Section -->
          <div v-if="isTourismAgency" class="service-card">
            <div class="card-header">
              <div class="card-header-content">
                <i class="pi pi-file card-icon"></i>
                <h3 class="card-title">Convenios con Hospedaje</h3>
              </div>
            </div>
            <div class="card-body">
              <div class="service-content">
                <div class="service-info">
                  <p class="service-description">
                    Crea un nuevo convenio con un hospedaje. Completa los datos del establecimiento y dale al alojamiento permiso a invitar planes para registrar ganancias de los consumos de sus clientes.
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
              </div>
            </div>
          </div>

          <!-- Non-profit Agreements Section -->
          <div class="service-card">
            <div class="card-header">
              <div class="card-header-content">
                <i class="pi pi-heart card-icon"></i>
                <h3 class="card-title">Convenios con instituciones sin fines de lucro</h3>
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
              </div>
            </div>
          </div>

          <!-- Credit Management Section -->
          <CreditManagement />

          <!-- Sales List Section -->
          <SalesList />

        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { computed } from 'vue';
import { storeToRefs } from 'pinia';
import { usePeopleStore } from '@/js/stores/people';
import CreditManagement from '@/js/components/common/CreditManagement.vue';
import SalesList from './agency-components/SalesList.vue';

const TURISMO_MODULE_ID = 5;

const peopleStore = usePeopleStore();
const { currentPerson } = storeToRefs(peopleStore);

const isTourismAgency = computed(() => {
  const agencyModuleId = currentPerson.value?.agency?.alfa_module_id ?? null;
  return agencyModuleId === TURISMO_MODULE_ID;
});
</script>

<style lang="scss" scoped>
/* Main Container */
.agency-dashboard-container {
  min-height: 100vh;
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
  padding: 2rem;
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
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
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
  .agency-content {
    padding: 1rem;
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
