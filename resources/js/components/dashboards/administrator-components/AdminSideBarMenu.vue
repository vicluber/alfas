<template>
  <div class="dashboard-container">
    <div class="bg-pattern-5">
      <div class="dashboard-content">
        
        <!-- Header Section -->
        <div class="dashboard-header">
          <div class="dashboard-header-content">
            <div class="dashboard-header-icon">
              <i class="pi pi-users"></i>
            </div>
            <h1 class="dashboard-title">Panel de Administración</h1>
            <p class="dashboard-subtitle">Gestiona usuarios y permisos del sistema</p>
          </div>
        </div>

        <!-- Main Content -->
        <div class="dashboard-body">
          <div class="content-grid">
            <!-- Agency Invitation Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-briefcase"></i>
                  <h3>Invitar Usuario de Agencia</h3>
                </div>
                <div class="modern-card-body">
                  <BaseForm @submit="onInviteAgency">
                    <div class="form-group">
                      <EmailField />
                    </div>
                    <div class="form-group">
                      <AlfaModuleField />
                    </div>
                    <div class="form-actions">
                      <Button type="submit" label="Enviar Invitación" class="action-btn" />
                    </div>
                  </BaseForm>
                </div>
              </div>
            </div>

            <!-- Business Invitation Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-shop"></i>
                  <h3>Invitar Usuario de Negocio</h3>
                </div>
                <div class="modern-card-body">
                  <BaseForm @submit="onInviteBusiness">
                    <div class="form-group">
                      <EmailField />
                    </div>
                    <div class="form-group">
                      <AlfaModuleField />
                    </div>
                    <div class="form-actions">
                      <Button type="submit" label="Enviar Invitación" class="action-btn" />
                    </div>
                  </BaseForm>
                </div>
              </div>
            </div>

            <!-- People Management Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-users"></i>
                  <h3>Gestión de Personas</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Administra todas las personas registradas en el sistema. Visualiza, edita y gestiona perfiles de usuarios.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/people-table" custom v-slot="{ navigate }">
                      <Button 
                        label="Gestionar Personas" 
                        @click="navigate" 
                        icon="pi pi-users"
                        class="action-btn" 
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>

            <!-- Business Management Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-building"></i>
                  <h3>Gestión de Negocios</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Administra todos los negocios registrados en el sistema. Visualiza, edita y gestiona información comercial.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/business-table" custom v-slot="{ navigate }">
                      <Button 
                        label="Gestionar Negocios" 
                        @click="navigate" 
                        icon="pi pi-building"
                        class="action-btn" 
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>

            <!-- Agency Management Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-briefcase"></i>
                  <h3>Gestión de Agencias</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Administra todas las agencias registradas en el sistema. Visualiza, edita y gestiona datos corporativos.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/agency-table" custom v-slot="{ navigate }">
                      <Button 
                        label="Gestionar Agencias" 
                        @click="navigate" 
                        icon="pi pi-briefcase"
                        class="action-btn" 
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>

            <!-- Alfa Modules Management Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-th-large"></i>
                  <h3>Gestión de Módulos Alfa</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Administra los módulos del sistema como Turismo, Cosmética, Gastronomía. Crea, edita y elimina módulos de negocio.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/alfa-modules" custom v-slot="{ navigate }">
                      <Button 
                        label="Gestionar Módulos" 
                        @click="navigate" 
                        icon="pi pi-th-large"
                        class="action-btn" 
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>

            <!-- Categories Management Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-tags"></i>
                  <h3>Gestión de Categorías</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Administra las categorías de productos del sistema. Crea, edita y organiza categorías con colores e iconos para una mejor experiencia visual.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/categories" custom v-slot="{ navigate }">
                      <Button 
                        label="Gestionar Categorías" 
                        @click="navigate" 
                        icon="pi pi-tags"
                        class="action-btn" 
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>

            <!-- Revenue Distribution Rules Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-percentage"></i>
                  <h3>Reglas de Distribución</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Configura cómo se distribuyen los ingresos entre plataforma, agencias, negocios y otros stakeholders según el tipo de transacción.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/revenue-distribution-rules" custom v-slot="{ navigate }">
                      <Button 
                        label="Gestionar Reglas" 
                        @click="navigate" 
                        icon="pi pi-percentage"
                        class="action-btn" 
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>

            <!-- Form Examples Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-code"></i>
                  <h3>Ejemplos de Formularios</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Compara los dos enfoques de formularios: Custom FormFields vs PrimeVue Default. Ve las diferencias visuales y de funcionalidad.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/form-examples/custom" custom v-slot="{ navigate }">
                      <Button 
                        label="Custom FormFields" 
                        @click="navigate" 
                        icon="pi pi-code"
                        class="action-btn mb-2" 
                      />
                    </router-link>
                    <router-link to="/admin/form-examples/primevue" custom v-slot="{ navigate }">
                      <Button 
                        label="PrimeVue Default" 
                        @click="navigate" 
                        icon="pi pi-wrench"
                        class="action-btn" 
                        severity="secondary"
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>

            <!-- Module Assignment Card -->
            <!-- COMMENTED OUT: Feature may not be needed anymore
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-map-marker"></i>
                  <h3>Asignación de Módulos</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Asigna módulos alfa a lugares específicos (estados, ciudades, barrios). Gestiona qué zonas tienen acceso a cada módulo.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/module-assignments" custom v-slot="{ navigate }">
                      <Button 
                        label="Gestionar Módulos" 
                        @click="navigate" 
                        icon="pi pi-map-marker"
                        class="action-btn" 
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>
            -->
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, AlfaModuleField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'

const toast = useToast()

const sendInvite = async (email, role, alfa_module_id) => {
  try {
    await api.sendInvitation({ email, role, alfa_module_id })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Invitación enviada', life: 3000 })
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo enviar la invitación', life: 3000 })
  }
}

const onInviteAgency = async (values) => {
  await sendInvite(values.email, 'agency_user', values.alfa_module_id)
}

const onInviteBusiness = async (values) => {
  await sendInvite(values.email, 'business_user', values.alfa_module_id)
}
</script>

<style lang="scss" scoped>
.form-group {
  margin-bottom: 1.5rem;
}

.form-actions {
  margin-top: 2rem;
}

.card-description {
  color: #495057;
  line-height: 1.6;
  margin-bottom: 1.5rem;
  font-size: 0.95rem;
}
</style>
