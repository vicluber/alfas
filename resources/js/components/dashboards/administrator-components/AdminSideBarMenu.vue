<template>
  <div class="dashboard-container">
    <div class="bg-pattern-5">
      <div class="dashboard-content">
        
        <!-- Main Content -->
        <div class="dashboard-body">
          <div class="content-grid">
            <!-- Agency Invitation Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-briefcase"></i>
                  <h3>Invitar Agencia</h3>
                </div>
                <div class="modern-card-body">
                  <BaseForm @submit="onInviteAgency" :validation-schema="inviteValidationSchema" :initial-values="{ free_plans: false }">
                    <div class="form-group">
                      <EmailField />
                    </div>
                    <div class="form-group">
                      <AlfaModuleField />
                    </div>
                    <div class="form-group">
                      <CheckboxField
                        name="free_plans"
                        label="Puede enviar planes gratuitos (sin cobro)"
                      />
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
                  <h3>Invitar Negocio</h3>
                </div>
                <div class="modern-card-body">
                  <BaseForm @submit="onInviteBusiness" :validation-schema="inviteValidationSchema">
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

            <!-- External User Invitation Card — DISABLED -->
            <!-- <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-user-plus"></i>
                  <h3>Invitar Excepcional</h3>
                </div>
                <div class="modern-card-body">
                  <BaseForm @submit="onInviteExternalUser" :validation-schema="inviteValidationSchema">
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
            </div> -->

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

            <!-- Revenue Distributions Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-chart-line"></i>
                  <h3>Distribuciones</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Vista de solo lectura para depurar cómo se repartieron los ingresos en cada factura.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/revenue-distributions" custom v-slot="{ navigate }">
                      <Button
                        label="Ver distribuciones"
                        @click="navigate"
                        icon="pi pi-chart-line"
                        class="action-btn"
                      />
                    </router-link>
                  </div>
                </div>
              </div>
            </div>

            <!-- Credits Management Card -->
            <div class="grid-item">
              <div class="modern-card">
                <div class="modern-card-header">
                  <i class="pi pi-wallet"></i>
                  <h3>Gestión de Créditos</h3>
                </div>
                <div class="modern-card-body">
                  <p class="card-description">
                    Administra los créditos de todas las personas en el sistema. Visualiza crédito disponible, retirado y total acumulado.
                  </p>
                  <div class="form-actions">
                    <router-link to="/admin/credits" custom v-slot="{ navigate }">
                      <Button
                        label="Gestionar Créditos"
                        @click="navigate"
                        icon="pi pi-wallet"
                        class="action-btn"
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
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, AlfaModuleField, CheckboxField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'

const toast = useToast()

// Local validation schema - ONLY fields in the invite forms (email and alfa_module_id)
const inviteValidationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  alfa_module_id: yup.number().required('Debe seleccionar un módulo')
})

const sendInvite = async (email, role, alfa_module_id, pays_plan = null) => {
  try {
    await api.sendInvitation({ email, role, alfa_module_id, pays_plan })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Invitación enviada', life: 3000 })
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo enviar la invitación', life: 3000 })
  }
}

const onInviteAgency = async (values) => {
  // free_plans checked = pays_plan false (doesn't pay)
  // free_plans unchecked = pays_plan true (must pay)
  const pays_plan = values.free_plans ? false : true
  await sendInvite(values.email, 'agency_user', values.alfa_module_id, pays_plan)
}

const onInviteBusiness = async (values) => {
  await sendInvite(values.email, 'business_user', values.alfa_module_id)
}

const onInviteExternalUser = async (values) => {
  try {
    await api.sendExternalUserInvitation({ 
      email: values.email, 
      alfa_module_id: values.alfa_module_id 
    })
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Invitación de usuario externo enviada correctamente', 
      life: 3000 
    })
  } catch (err) {
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: 'No se pudo enviar la invitación de usuario externo', 
      life: 3000 
    })
  }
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
