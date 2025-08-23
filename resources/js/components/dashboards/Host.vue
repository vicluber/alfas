<template>
  <div class="host-dashboard">
    <div class="row">
      <div class="col-12">
        <div>
          <div class="card mb-3">
            <div class="row g-0">
              <div class="col-md-8">
                <div class="card-body">
                  <h5 class="card-title">Convenio</h5>
                  <p class="card-text">Chequea el estado de tu agreement (Solo muestra los datos y dice si está vigente).</p>
                  <p class="card-text"><small class="text-muted"></small></p>
                </div>
              </div>
              <div class="col-md-4 d-flex align-items-center justify-content-center">
                <router-link to="/host/check-agreement-status" custom v-slot="{ navigate }">
                  <Button label="Checkear convenio" severity="secondary" @click="navigate" icon="pi pi-file"
                    class="w-75" />
                </router-link>
              </div>
            </div>
            <div class="row justify-content-center align-items-center my-3"></div>
          </div>
        </div>
      </div>
      <div class="col-12">
        <div>
          <div class="card mb-3">
            <div class="row g-0">
              <div class="col-md-8">
                <div class="card-body">
                  <h5 class="card-title">Asignar plan a huesped</h5>
                  <p class="card-text">Con está opción inicias el proceso de venta y asignas el Plan de Ahorro infinito a tu huesped.</p>
                  <p class="card-text"><small class="text-muted"></small></p>
                </div>
              </div>
              <div class="col-md-4 d-flex align-items-center justify-content-center">
                <router-link to="/host/host-plan-init" custom v-slot="{ navigate }">
                  <Button label="Enviar invitación a plan" severity="secondary" @click="navigate" icon="pi pi-heart"
                    class="w-75" />
                </router-link>
              </div>
            </div>
            <div class="row justify-content-center align-items-center my-3"></div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
</script>

<style scoped>
.host-dashboard {
  padding: 2rem;
}

@media (max-width: 768px) {
  .host-dashboard {
    padding: 1rem;
  }
}

@media (max-width: 480px) {
  .host-dashboard {
    padding: 0.75rem;
  }
}
</style>