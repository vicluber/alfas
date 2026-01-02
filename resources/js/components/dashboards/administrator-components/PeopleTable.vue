<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-users"></i>
          </div>
          <h1 class="dashboard-title">Gestión de Personas</h1>
          <p class="dashboard-subtitle">Administra perfiles de usuarios y sus datos personales</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Role-based Table Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-table"></i>
            <h3>Gestión por Roles</h3>
          </div>
          <div class="modern-card-body">
            <!-- Search Section -->
            <div class="search-section">
              <PeopleSearch :people="currentRolePeople" @select="viewDetails" />
            </div>

            <!-- Role Tabs -->
            <TabView v-model:activeIndex="activeTab" @tab-change="onTabChange" class="role-tabs">
              <!-- Client Tab -->
              <TabPanel header="Clientes">
                <DataTable :value="currentRolePeople" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
                  <Column field="id" header="ID"></Column>
                  <Column header="Nombre">
                    <template #body="{ data }">
                      {{ data.last_name }} {{ data.first_name }}
                    </template>
                  </Column>
                  <Column header="Email">
                    <template #body="{ data }">
                      <span v-if="data.user?.email">{{ data.user.email }}</span>
                      <span v-else class="text-muted">Sin usuario</span>
                    </template>
                  </Column>
                  <Column header="Plan Activo">
                    <template #body="{ data }">
                      <Tag v-if="data.user?.has_active_plan" 
                           value="Plan Activo" 
                           severity="success" 
                           icon="pi pi-check-circle"
                           v-tooltip.top="data.user?.active_plan?.city?.name ? `${data.user.active_plan.city.name}` : 'Plan activo'" />
                      <Tag v-else value="Sin plan" severity="secondary" icon="pi pi-times-circle" />
                    </template>
                  </Column>
                  <Column class="w-24 text-end">
                    <template #body="{ data }">
                      <div class="table-actions">
                        <Button icon="pi pi-search" @click="viewDetails(data)" severity="secondary" rounded class="table-action-btn" />
                        <Button icon="pi pi-pencil" @click="editDetails(data)" severity="success" rounded class="table-action-btn" />
                        <Button icon="pi pi-trash" @click="confirmDelete(data)" severity="danger" rounded class="table-action-btn" />
                      </div>
                    </template>
                  </Column>
                </DataTable>
              </TabPanel>

              <!-- Business Tab -->
              <TabPanel header="Negocios">
                <DataTable :value="currentRolePeople" v-model:filters="businessFilters" filterDisplay="row" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
                  <Column field="id" header="ID" :showFilterMenu="false"></Column>
                  <Column header="Nombre" :showFilterMenu="false">
                    <template #body="{ data }">
                      {{ data.last_name }} {{ data.first_name }}
                    </template>
                  </Column>
                  <Column header="Email" :showFilterMenu="false">
                    <template #body="{ data }">
                      <span v-if="data.user?.email">{{ data.user.email }}</span>
                      <span v-else class="text-muted">Sin usuario</span>
                    </template>
                  </Column>
                  <Column header="Negocio" :showFilterMenu="false">
                    <template #body="{ data }">
                      <span v-if="data.business">{{ data.business.name }}</span>
                      <span v-else class="text-muted">-</span>
                    </template>
                  </Column>
                  <Column field="business.city.name" header="Ciudad Negocio" :showFilterMenu="false">
                    <template #body="{ data }">
                      <span v-if="data.business?.city?.name">{{ data.business.city.name }}</span>
                      <span v-else class="text-muted">-</span>
                    </template>
                    <template #filter="{ filterModel, filterCallback }">
                      <InputText v-model="filterModel.value" @input="filterCallback()" placeholder="Buscar ciudad" class="p-column-filter" />
                    </template>
                  </Column>
                  <Column field="business.neighborhood.name" header="Barrio Negocio" :showFilterMenu="false">
                    <template #body="{ data }">
                      <span v-if="data.business?.neighborhood?.name">{{ data.business.neighborhood.name }}</span>
                      <span v-else class="text-muted">-</span>
                    </template>
                    <template #filter="{ filterModel, filterCallback }">
                      <InputText v-model="filterModel.value" @input="filterCallback()" placeholder="Buscar barrio" class="p-column-filter" />
                    </template>
                  </Column>
                  <Column class="w-24 text-end" :showFilterMenu="false">
                    <template #body="{ data }">
                      <div class="table-actions">
                        <Button icon="pi pi-search" @click="viewDetails(data)" severity="secondary" rounded class="table-action-btn" />
                        <Button icon="pi pi-pencil" @click="editDetails(data)" severity="success" rounded class="table-action-btn" />
                        <Button icon="pi pi-trash" @click="confirmDelete(data)" severity="danger" rounded class="table-action-btn" />
                      </div>
                    </template>
                  </Column>
                </DataTable>
              </TabPanel>

              <!-- Agency Tab -->
              <TabPanel header="Agencias">
                <DataTable :value="currentRolePeople" v-model:filters="agencyFilters" filterDisplay="row" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
                  <Column field="id" header="ID" :showFilterMenu="false"></Column>
                  <Column header="Nombre" :showFilterMenu="false">
                    <template #body="{ data }">
                      {{ data.last_name }} {{ data.first_name }}
                    </template>
                  </Column>
                  <Column header="Email" :showFilterMenu="false">
                    <template #body="{ data }">
                      <span v-if="data.user?.email">{{ data.user.email }}</span>
                      <span v-else class="text-muted">Sin usuario</span>
                    </template>
                  </Column>
                  <Column header="Agencia" :showFilterMenu="false">
                    <template #body="{ data }">
                      <span v-if="data.agency">{{ data.agency.name }}</span>
                      <span v-else class="text-muted">-</span>
                    </template>
                  </Column>
                  <Column field="agency.city.name" header="Ciudad Agencia" :showFilterMenu="false">
                    <template #body="{ data }">
                      <span v-if="data.agency?.city?.name">{{ data.agency.city.name }}</span>
                      <span v-else class="text-muted">-</span>
                    </template>
                    <template #filter="{ filterModel, filterCallback }">
                      <InputText v-model="filterModel.value" @input="filterCallback()" placeholder="Buscar ciudad" class="p-column-filter" />
                    </template>
                  </Column>
                  <Column field="agency.neighborhood.name" header="Barrio Agencia" :showFilterMenu="false">
                    <template #body="{ data }">
                      <span v-if="data.agency?.neighborhood?.name">{{ data.agency.neighborhood.name }}</span>
                      <span v-else class="text-muted">-</span>
                    </template>
                    <template #filter="{ filterModel, filterCallback }">
                      <InputText v-model="filterModel.value" @input="filterCallback()" placeholder="Buscar barrio" class="p-column-filter" />
                    </template>
                  </Column>
                  <Column class="w-24 text-end" :showFilterMenu="false">
                    <template #body="{ data }">
                      <div class="table-actions">
                        <Button icon="pi pi-search" @click="viewDetails(data)" severity="secondary" rounded class="table-action-btn" />
                        <Button icon="pi pi-pencil" @click="editDetails(data)" severity="success" rounded class="table-action-btn" />
                        <Button icon="pi pi-trash" @click="confirmDelete(data)" severity="danger" rounded class="table-action-btn" />
                      </div>
                    </template>
                  </Column>
                </DataTable>
              </TabPanel>

              <!-- Host Tab -->
              <TabPanel header="Hosts">
                <DataTable :value="currentRolePeople" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
                  <Column field="id" header="ID"></Column>
                  <Column header="Nombre">
                    <template #body="{ data }">
                      {{ data.last_name }} {{ data.first_name }}
                    </template>
                  </Column>
                  <Column header="Email">
                    <template #body="{ data }">
                      <span v-if="data.user?.email">{{ data.user.email }}</span>
                      <span v-else class="text-muted">Sin usuario</span>
                    </template>
                  </Column>
                  <Column class="w-24 text-end">
                    <template #body="{ data }">
                      <div class="table-actions">
                        <Button icon="pi pi-search" @click="viewDetails(data)" severity="secondary" rounded class="table-action-btn" />
                        <Button icon="pi pi-pencil" @click="editDetails(data)" severity="success" rounded class="table-action-btn" />
                        <Button icon="pi pi-trash" @click="confirmDelete(data)" severity="danger" rounded class="table-action-btn" />
                      </div>
                    </template>
                  </Column>
                </DataTable>
              </TabPanel>
            </TabView>
          </div>
        </div>

      </div>
    </div>
  </div>

      <Dialog v-model:visible="visibleDetails" header="Informacion personal" :draggable="false" :modal="true" :style="{ width: '35rem' }">
        <div class="person-details">
          <p><strong>ID Persona:</strong> {{ selectedPerson?.id }}</p>
          <p><strong>Nombre completo:</strong> {{ selectedPerson?.last_name }} {{ selectedPerson?.first_name }}</p>
          <p><strong>Fecha de creacion:</strong> {{ new Date(selectedPerson?.created_at).toLocaleDateString('es-AR') }}</p>
          <p v-if="selectedPerson?.city"><strong>Ciudad:</strong> {{ selectedPerson?.city?.name }}</p>
          <p v-if="selectedPerson?.state"><strong>Provincia:</strong> {{ selectedPerson?.state?.name }}</p>

          <div v-if="selectedPerson?.user" class="user-info-section">
            <h5>Informacion de Usuario</h5>
            <p><strong>ID Usuario:</strong> {{ selectedPerson?.user?.id }}</p>
            <p><strong>Email:</strong> {{ selectedPerson?.user?.email }}</p>
            <p><strong>Rol:</strong> {{ getRoleLabel(selectedPerson?.user?.role) }}</p>
            <p v-if="userModuleLabel"><strong>Alfa Módulo:</strong> {{ userModuleLabel }}</p>
          </div>

          <div v-if="activePlan" class="user-info-section">
            <h5>Plan Activo</h5>
            <p><strong>ID Plan:</strong> {{ activePlan.id }}</p>
            <p><strong>Alfa Módulo:</strong> {{ getPlanModuleLabel(activePlan) }}</p>
            <p v-if="activePlan.city"><strong>Ciudad:</strong> {{ activePlan.city?.name }}</p>
            <p v-if="activePlan.neighborhood"><strong>Barrio:</strong> {{ activePlan.neighborhood?.name }}</p>
            <p><strong>Método de Adquisición:</strong> {{ getAcquisitionMethodLabel(activePlan.acquisition_method) }}</p>
            <p><strong>Fecha Inicio:</strong> {{ new Date(activePlan.starting_date).toLocaleDateString('es-AR') }}</p>
            <p><strong>Fecha Fin:</strong> {{ new Date(activePlan.ending_date).toLocaleDateString('es-AR') }}</p>
            <p><strong>Estado:</strong> <Tag :value="activePlan.active ? 'Activo' : 'Inactivo'" :severity="activePlan.active ? 'success' : 'danger'" /></p>
          </div>

          <div v-if="selectedPerson?.business" class="user-info-section">
            <h5>Información de Negocio</h5>
            <p><strong>ID Negocio:</strong> {{ selectedPerson?.business?.id }}</p>
            <p><strong>Nombre:</strong> {{ selectedPerson?.business?.name }}</p>
            <p><strong>Email:</strong> {{ selectedPerson?.business?.company_email || 'Sin email' }}</p>
            <p v-if="selectedPerson?.business?.city"><strong>Ciudad:</strong> {{ selectedPerson?.business?.city?.name }}</p>
            <p v-if="selectedPerson?.business?.state"><strong>Provincia:</strong> {{ selectedPerson?.business?.state?.name }}</p>
            <p v-if="businessModuleLabel"><strong>Alfa Módulo:</strong> {{ businessModuleLabel }}</p>
          </div>

          <div v-if="selectedPerson?.agency" class="user-info-section">
            <h5>Información de Agencia</h5>
            <p><strong>ID Agencia:</strong> {{ selectedPerson?.agency?.id }}</p>
            <p><strong>Nombre:</strong> {{ selectedPerson?.agency?.name }}</p>
            <p><strong>Email:</strong> {{ selectedPerson?.agency?.company_email || 'Sin email' }}</p>
            <p v-if="selectedPerson?.agency?.city"><strong>Ciudad:</strong> {{ selectedPerson?.agency?.city?.name }}</p>
            <p v-if="selectedPerson?.agency?.state"><strong>Provincia:</strong> {{ selectedPerson?.agency?.state?.name }}</p>
            <p v-if="agencyModuleLabel"><strong>Alfa Módulo:</strong> {{ agencyModuleLabel }}</p>
          </div>

          <div v-if="creditData && shouldShowCredits" class="user-info-section">
            <h5>Información de Créditos</h5>
            <p><strong>Disponible:</strong> ${{ formatCurrency(creditData.available_credit) }}</p>
            <p><strong>Total Retirado:</strong> ${{ formatCurrency(creditData.total_withdrawn) }}</p>

            <div v-if="selectedPerson?.mp_alias && totalUnwithdrawn > 0" class="mt-3">
              <Button
                label="Transferir a MercadoPago"
                icon="pi pi-send"
                severity="success"
                :loading="isTransferring"
                @click="confirmTransfer"
                class="w-100"
              />
              <p class="text-muted mt-2" style="font-size: 0.85rem;">
                Transferir ${{ formatCurrency(totalUnwithdrawn) }} a {{ selectedPerson.mp_alias }}
              </p>
            </div>
            <div v-else-if="!selectedPerson?.mp_alias && totalUnwithdrawn > 0" class="mt-3">
              <p class="text-warning" style="font-size: 0.9rem;">
                <i class="pi pi-exclamation-triangle"></i> Usuario no tiene alias de MercadoPago configurado
              </p>
            </div>
          </div>
        </div>
      </Dialog>

      <Dialog v-model:visible="visibleEditDetails" header="Editar Datos" :draggable="false" :modal="true" :style="{ width: '40rem' }">
        <div class="accordion" id="personAccordion">
          <div class="accordion-item">
            <h2 class="accordion-header">
              <button class="accordion-button" :class="{ collapsed: !accordionOpen.person }" type="button" @click="toggleAccordion('person')">
                Datos de Persona
              </button>
            </h2>
            <div class="accordion-collapse" :class="['accordion-collapse collapse', { show: accordionOpen.person }]">
              <div class="accordion-body">
                <BaseForm :initialValues="personInitialValues" :resetOnSubmit="false" @submit="onPersonSubmit" :validation-schema="personValidationSchema">
                  <div class="row">
                    <NumberField name="personId" label="ID Persona" className="col-12" :disabled="true" />
                  </div>
                  <div class="row">
                    <TextField name="firstName" label="Nombre" className="col-6" />
                    <TextField name="lastName" label="Apellido" className="col-6" />
                  </div>
                  <div class="row">
                    <TextField name="cityName" label="Ciudad" className="col-6" :disabled="true" />
                    <TextField name="stateName" label="Provincia" className="col-6" :disabled="true" />
                  </div>
                  <div class="row">
                    <TextField name="createdAt" label="Creado el" className="col-12" :disabled="true" />
                  </div>
                  <div class="d-flex justify-content-end mt-3">
                    <Button type="submit" label="Guardar persona" severity="secondary" />
                  </div>
                </BaseForm>
              </div>
            </div>
          </div>

          <div class="accordion-item" v-if="selectedPerson?.user">
            <h2 class="accordion-header">
              <button class="accordion-button" :class="{ collapsed: !accordionOpen.user }" type="button" @click="toggleAccordion('user')">
                Datos de Usuario
              </button>
            </h2>
            <div class="accordion-collapse" :class="['accordion-collapse collapse', { show: accordionOpen.user }]">
              <div class="accordion-body">
                <BaseForm :initialValues="userInitialValues" :resetOnSubmit="false" @submit="onUserSubmit" :validation-schema="userValidationSchema">
                  <div class="row">
                    <NumberField name="userId" label="ID Usuario" className="col-12" :disabled="true" />
                  </div>
                  <div class="row">
                    <EmailField name="email" label="Email" className="col-12" />
                  </div>
                  <div class="row">
                    <SelectField name="role" label="Rol" :options="roleOptions" className="col-12" />
                  </div>
                  <div class="d-flex justify-content-end mt-3">
                    <Button type="submit" label="Guardar usuario" severity="secondary" />
                  </div>
                </BaseForm>
              </div>
            </div>
          </div>

          <div class="accordion-item" v-if="selectedPerson?.business">
            <h2 class="accordion-header">
              <button class="accordion-button" :class="{ collapsed: !accordionOpen.business }" type="button" @click="toggleAccordion('business')">
                Datos de Negocio
              </button>
            </h2>
            <div class="accordion-collapse" :class="['accordion-collapse collapse', { show: accordionOpen.business }]">
              <div class="accordion-body">
                <BaseForm :initialValues="businessInitialValues" :resetOnSubmit="false" @submit="onBusinessSubmit" :validation-schema="businessValidationSchema">
                  <div class="row">
                    <NumberField name="businessId" label="ID Negocio" className="col-12" :disabled="true" />
                  </div>
                  <div class="row">
                    <TextField name="businessName" label="Nombre" className="col-12" />
                  </div>
                  <div class="row">
                    <EmailField name="businessEmail" label="Email" className="col-12" />
                  </div>
                  <div class="row">
                    <TextField name="businessAddress" label="Dirección" className="col-12" />
                  </div>
                  <div class="row">
                    <TextField name="businessCity" label="Ciudad" className="col-6" :disabled="true" />
                    <TextField name="businessState" label="Provincia" className="col-6" :disabled="true" />
                  </div>
                  <div class="d-flex justify-content-end mt-3">
                    <Button type="submit" label="Guardar negocio" severity="secondary" />
                  </div>
                </BaseForm>
              </div>
            </div>
          </div>

          <div class="accordion-item" v-if="selectedPerson?.agency">
            <h2 class="accordion-header">
              <button class="accordion-button" :class="{ collapsed: !accordionOpen.agency }" type="button" @click="toggleAccordion('agency')">
                Datos de Agencia
              </button>
            </h2>
            <div class="accordion-collapse" :class="['accordion-collapse collapse', { show: accordionOpen.agency }]">
              <div class="accordion-body">
                <BaseForm :initialValues="agencyInitialValues" :resetOnSubmit="false" @submit="onAgencySubmit" :validation-schema="agencyValidationSchema">
                  <div class="row">
                    <NumberField name="agencyId" label="ID Agencia" className="col-12" :disabled="true" />
                  </div>
                  <div class="row">
                    <TextField name="agencyName" label="Nombre" className="col-12" />
                  </div>
                  <div class="row">
                    <EmailField name="agencyEmail" label="Email" className="col-12" />
                  </div>
                  <div class="row">
                    <TextField name="agencyAddress" label="Dirección" className="col-12" />
                  </div>
                  <div class="row">
                    <TextField name="agencyCity" label="Ciudad" className="col-6" :disabled="true" />
                    <TextField name="agencyState" label="Provincia" className="col-6" :disabled="true" />
                  </div>
                  <div class="d-flex justify-content-end mt-3">
                    <Button type="submit" label="Guardar agencia" severity="secondary" />
                  </div>
                </BaseForm>
              </div>
            </div>
          </div>
        </div>
      </Dialog>

  <ConfirmDialog></ConfirmDialog>
</template>

<script setup>
import { Button, Column, DataTable, Dialog, Tag, ConfirmDialog, TabView, TabPanel, InputText } from 'primevue';
import { onMounted, ref, computed } from 'vue';
import { useToast } from 'primevue/usetoast';
import { useConfirm } from 'primevue/useconfirm';
import * as yup from 'yup';
import api from '../../../services/api';
import PeopleSearch from './PeopleSearch.vue';
import { roles, getRoleLabel } from '../../../enums/roles';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { EmailField, NumberField, SelectField, TextField } from '@/js/components/common/form-fields';

const toast = useToast();
const confirm = useConfirm();

// Local validation schemas - one for each form
const personValidationSchema = yup.object({
  firstName: yup.string().max(20, 'Máximo 20 caracteres').required('El nombre es obligatorio'),
  lastName: yup.string().max(20, 'Máximo 20 caracteres').required('El apellido es obligatorio')
})

const userValidationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  role: yup.string().required('El rol es obligatorio')
})

const businessValidationSchema = yup.object({
  businessName: yup.string().required('El nombre del negocio es obligatorio'),
  businessEmail: yup.string().email('Email no es válido'),
  businessAddress: yup.string()
})

const agencyValidationSchema = yup.object({
  agencyName: yup.string().required('El nombre de la agencia es obligatorio'),
  agencyEmail: yup.string().email('Email no es válido'),
  agencyAddress: yup.string()
})

const people = ref([])
const activeTab = ref(0)
const accordionOpen = ref({
  person: true,
  user: false,
  business: false,
  agency: false,
})

// Filters for Business and Agency tabs
const businessFilters = ref({
  'business.city.name': { value: null, matchMode: 'contains' },
  'business.neighborhood.name': { value: null, matchMode: 'contains' }
})

const agencyFilters = ref({
  'agency.city.name': { value: null, matchMode: 'contains' },
  'agency.neighborhood.name': { value: null, matchMode: 'contains' }
})

const roleMapping = [
  'client',       // Tab 0: Clientes
  'business_user', // Tab 1: Negocios
  'agency_user',   // Tab 2: Agencias
  'host_user'      // Tab 3: Hosts
]

const currentRolePeople = computed(() => {
  const selectedRole = roleMapping[activeTab.value]
  return people.value.filter(person => person.user?.role === selectedRole)
})

const selectedPerson = ref(null);
const visibleDetails = ref(false);
const visibleEditDetails = ref(false);
const roleOptions = Object.values(roles);
const creditData = ref(null);
const isTransferring = ref(false);

const getModuleLabel = (entity) => {
  if (!entity) return null;
  const moduleName = entity.alfa_module?.name || entity.alfaModule?.name || null;
  const moduleId = entity.alfa_module_id ?? entity.alfaModuleId ?? null;

  if (moduleName && moduleId) return `${moduleName} (ID ${moduleId})`;
  if (moduleName) return moduleName;
  if (moduleId) return `ID ${moduleId}`;
  return null;
};

const userModuleLabel = computed(() => getModuleLabel(selectedPerson.value?.user));
const businessModuleLabel = computed(() => getModuleLabel(selectedPerson.value?.business));
const agencyModuleLabel = computed(() => getModuleLabel(selectedPerson.value?.agency));

const formatCurrency = (amount) => {
  return Number(amount || 0).toFixed(2);
};

const shouldShowCredits = computed(() => {
  const role = selectedPerson.value?.user?.role;
  return role === 'agency_user' || role === 'business_user';
});

const totalUnwithdrawn = computed(() => {
  if (!creditData.value) return 0;
  return creditData.value.available_credit || 0;
});

const viewDetails = async (data) => {
  // Always refresh from API so we include related data like alfa_module_id/name
  const res = await api.getPerson(data.id);
  selectedPerson.value = res.data?.data ?? res.data ?? data;

  // Load credits if applicable for this role
  if (shouldShowCredits.value) {
    try {
      const creditRes = await api.getPersonCredits(selectedPerson.value.id);
      creditData.value = creditRes.data?.data;
    } catch (error) {
      console.error('Error loading credits:', error);
      creditData.value = null;
    }
  } else {
    creditData.value = null;
  }

  visibleDetails.value = true;
};

const editDetails = async (data) => {
  const res = await api.getPerson(data.id)
  
  selectedPerson.value = res.data?.data ?? res.data;
  console.log(selectedPerson);
  accordionOpen.value = {
    person: true,
    user: false,
    business: false,
    agency: false,
  };
  visibleEditDetails.value = true;
};

const onTabChange = (event) => {
  activeTab.value = event.index
}

const loadTableData = async () => {
  try {
    const response = await api.getPeople();
    const rawData = response.data.data;

    if (!Array.isArray(rawData)) {
      throw new Error("Formato de respuesta de API inválido");
    }
    people.value = rawData;
  } catch (error) {
    console.error("Error cargando datos de tabla:", error);
  }
};

const confirmDelete = (person) => {
  confirm.require({
    message: `¿Estás seguro que deseas eliminar a ${person.first_name} ${person.last_name}?`,
    header: 'Confirmar Eliminación',
    icon: 'pi pi-exclamation-triangle',
    accept: () => deletePerson(person),
    acceptClass: 'p-button-danger'
  });
};

const deletePerson = async (person) => {
  try {
    await api.deletePerson(person.id);
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Persona eliminada correctamente', life: 3000 });
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo eliminar la persona', life: 3000 });
  }
};

const confirmTransfer = () => {
  confirm.require({
    message: `¿Transferir $${formatCurrency(totalUnwithdrawn.value)} a ${selectedPerson.value.mp_alias}?`,
    header: 'Confirmar Transferencia',
    icon: 'pi pi-question-circle',
    accept: transferRevenue,
    acceptLabel: 'Transferir',
    rejectLabel: 'Cancelar',
    acceptClass: 'p-button-success'
  });
};

const transferRevenue = async () => {
  isTransferring.value = true;
  try {
    const response = await api.transferPersonCredits(
      selectedPerson.value.id,
      selectedPerson.value.mp_alias
    );

    toast.add({
      severity: 'success',
      summary: 'Transferencia Exitosa',
      detail: `Se transfirieron $${formatCurrency(response.data.data.amount)} a ${selectedPerson.value.mp_alias}`,
      life: 5000
    });

    // Reload credit data to reflect the transfer
    const creditRes = await api.getPersonCredits(selectedPerson.value.id);
    creditData.value = creditRes.data?.data;

  } catch (error) {
    const message = error.response?.data?.message || 'Error al procesar la transferencia';
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: message,
      life: 5000
    });
  } finally {
    isTransferring.value = false;
  }
};

onMounted(loadTableData);

const personInitialValues = computed(() => ({
  personId: selectedPerson.value?.id ?? '',
  firstName: selectedPerson.value?.first_name ?? '',
  lastName: selectedPerson.value?.last_name ?? '',
  cityName: selectedPerson.value?.city?.name ?? '',
  stateName: selectedPerson.value?.state?.name ?? '',
  createdAt: selectedPerson.value?.created_at
    ? new Date(selectedPerson.value.created_at).toLocaleDateString('es-AR')
    : '',
}));

const userInitialValues = computed(() => ({
  userId: selectedPerson.value?.user?.id ?? '',
  email: selectedPerson.value?.user?.email ?? '',
  role: selectedPerson.value?.user?.role ?? '',
}));

const businessInitialValues = computed(() => ({
  businessId: selectedPerson.value?.business?.id ?? '',
  businessName: selectedPerson.value?.business?.name ?? '',
  businessEmail: selectedPerson.value?.business?.company_email ?? '',
  businessAddress: selectedPerson.value?.business?.address ?? '',
  businessCity: selectedPerson.value?.business?.city?.name ?? '',
  businessState: selectedPerson.value?.business?.state?.name ?? '',
}));

const agencyInitialValues = computed(() => ({
  agencyId: selectedPerson.value?.agency?.id ?? '',
  agencyName: selectedPerson.value?.agency?.name ?? '',
  agencyEmail: selectedPerson.value?.agency?.company_email ?? '',
  agencyAddress: selectedPerson.value?.agency?.address ?? '',
  agencyCity: selectedPerson.value?.agency?.city?.name ?? '',
  agencyState: selectedPerson.value?.agency?.state?.name ?? '',
}));

const toggleAccordion = (section) => {
  accordionOpen.value = {
    ...accordionOpen.value,
    [section]: !accordionOpen.value[section],
  };
};

const refreshSelectedPerson = async () => {
  if (!selectedPerson.value?.id) return;
  const res = await api.getPerson(selectedPerson.value.id);
  selectedPerson.value = res.data?.data ?? res.data;
};

const onPersonSubmit = async (values) => {
  if (!selectedPerson.value?.id) return;
  try {
    await api.editPerson(selectedPerson.value.id, {
      first_name: values.firstName,
      last_name: values.lastName,
      city_id: selectedPerson.value.city?.id ?? selectedPerson.value.city_id,
      state_id: selectedPerson.value.state?.id ?? selectedPerson.value.state_id,
    });
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Persona actualizada', life: 3000 });
    await refreshSelectedPerson();
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo actualizar la persona', life: 3000 });
  }
};

const onUserSubmit = async (values) => {
  if (!selectedPerson.value?.user?.id) return;
  try {
    await api.updateUser(selectedPerson.value.user.id, {
      email: values.email,
      role: values.role,
    });
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Usuario actualizado', life: 3000 });
    await refreshSelectedPerson();
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo actualizar el usuario', life: 3000 });
  }
};

const onBusinessSubmit = async (values) => {
  if (!selectedPerson.value?.business?.id) return;
  try {
    await api.updateBusiness(selectedPerson.value.business.id, {
      name: values.businessName,
      company_email: values.businessEmail,
      address: values.businessAddress,
    });
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Negocio actualizado', life: 3000 });
    await refreshSelectedPerson();
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo actualizar el negocio', life: 3000 });
  }
};

const onAgencySubmit = async (values) => {
  if (!selectedPerson.value?.agency?.id) return;
  try {
    await api.updateAgency(selectedPerson.value.agency.id, {
      name: values.agencyName,
      company_email: values.agencyEmail,
      address: values.agencyAddress,
    });
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Agencia actualizada', life: 3000 });
    await refreshSelectedPerson();
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo actualizar la agencia', life: 3000 });
  }
};

</script>

<style scoped>
:deep(.p-column-filter) {
  width: 100%;
  padding: 0.5rem;
  font-size: 0.875rem;
}

:deep(.p-datatable-thead > tr > th) {
  background: #f8f9fa;
  color: #495057;
  font-weight: 600;
}

:deep(.p-datatable-thead > tr:nth-child(2) > th) {
  padding: 0.5rem;
}
</style>
