<template>
  <div class="host-dashboard-container">
    <div class="host-content">

      <!-- Header Section -->
      <div class="host-header">
        <div class="header-content">
          <div class="row">
            <div class="col-10">
              <h1 class="host-title">Panel de hospedaje</h1>
              <p class="host-subtitle">Asigná planes a tus huéspedes y ofreceles los beneficios de Alfas</p>
            </div>
            <div class="col-2">
              <div class="header-icon">
                <i class="pi pi-home"></i>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Main Content -->
      <div class="host-main">
        <div class="service-card">
          <div class="card-header">
            <div class="card-header-content">
              <i class="pi pi-heart card-icon"></i>
              <h3 class="card-title">Invitar a plan</h3>
            </div>
          </div>
          <div class="card-body">
            <div class="service-content">
              <div class="service-info">
                <p class="service-description">
                  Con esta opción iniciás el proceso de venta y asignás el Plan de Ahorro Infinito a tu huésped.
                </p>
                <div class="service-actions">
                  <router-link to="/host/host-plan-init" custom v-slot="{ navigate }">
                    <Button
                      label="Enviar invitación a plan"
                      @click="navigate"
                      icon="pi pi-send"
                      class="action-btn primary-btn"
                    />
                  </router-link>
                </div>
              </div>
            </div>
          </div>
        </div>

        <HostSalesList />
        <HostAgreementsList />
        <HostRevenueDistributionsList />

      </div>

    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import HostSalesList from './host-components/HostSalesList.vue';
import HostAgreementsList from './host-components/HostAgreementsList.vue';
import HostRevenueDistributionsList from './host-components/HostRevenueDistributionsList.vue';
</script>

<style lang="scss" scoped>
.host-dashboard-container {
  min-height: 100vh;
}

.host-content {
  position: relative;
  z-index: 1;
  padding: 2rem;
  height: 100%;
}

/* Header Section */
.host-header {
  text-align: center;
  color: white;
  margin-bottom: 3rem;
  animation: fadeInUp 0.8s ease-out;
}

.header-content {
  max-width: 1200px;
  margin: 0 auto;
}

.header-icon {
  font-size: 4rem;
  color: $highlight-primary;
  margin-bottom: 1.5rem;
  text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
  animation: brandPulse 3s ease-in-out infinite;
}

.host-title {
  font-size: 2.5rem;
  font-weight: 800;
  margin-bottom: 1rem;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  line-height: 1.2;
  text-align: left;
}

.host-subtitle {
  text-align: left;
  font-size: 1.2rem;
  opacity: 0.9;
  line-height: 1.6;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Main Content */
.host-main {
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
  from { opacity: 0; transform: translateY(30px); }
  to   { opacity: 1; transform: translateY(0); }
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

/* Responsive */
@media (max-width: 768px) {
  .host-content {
    padding: 1rem;
  }

  .host-title {
    font-size: 2rem;
  }

  .host-subtitle {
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

  :deep(.action-btn) {
    min-width: 100%;
  }
}

@media (max-width: 480px) {
  .host-title {
    font-size: 1.8rem;
  }

  .header-icon {
    font-size: 2.5rem;
  }

  .card-body {
    padding: 1rem;
  }
}
</style>
