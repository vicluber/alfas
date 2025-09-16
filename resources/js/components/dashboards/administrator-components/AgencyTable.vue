<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-briefcase"></i>
          </div>
          <h1 class="dashboard-title">Gestión de Agencias</h1>
          <p class="dashboard-subtitle">Administra las agencias y sus datos comerciales</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Search Section -->
        <div class="modern-card agency-search-section">
          <div class="modern-card-header">
            <i class="pi pi-search"></i>
            <h3>Buscar Agencia</h3>
          </div>
          <div class="modern-card-body">
            <AgencySearch :agencies="agencies" @select="viewDetails" />
          </div>
        </div>

        <!-- Data Table Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-table"></i>
            <h3>Lista de Agencias</h3>
          </div>
          <div class="modern-card-body">
            <DataTable :value="agencies" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
              <Column field="id" header="ID"></Column>
              
              <Column header="Nombre">
                <template #body="{ data }">
                  {{ data.name }}
                </template>
              </Column>

              <Column header="Email">
                <template #body="{ data }">
                  {{ data.company_email || '-' }}
                </template>
              </Column>

              <Column header="Número Fiscal">
                <template #body="{ data }">
                  {{ data.tax_number || '-' }}
                </template>
              </Column>

              <Column header="Ciudad">
                <template #body="{ data }">
                  <span v-if="data.city">{{ data.city.name }}</span>
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column header="Provincia">
                <template #body="{ data }">
                  <span v-if="data.state">{{ data.state.name }}</span>
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column field="created_at" header="Fecha Creación">
                <template #body="{ data }">
                  {{ new Date(data.created_at).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: '2-digit' }) }}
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
          </div>
        </div>

        <!-- Create Agency Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-plus-circle"></i>
            <h3>Crear Nueva Agencia</h3>
          </div>
          <div class="modern-card-body">
            <BaseForm @submit="onFormSubmit" autocomplete="off">
              <div class="form-row">
                <AgencyNameField />
                <EmailField />
              </div>
              <div class="form-row">
                <TaxNumberField />
              </div>
              <Location />
              <div class="form-actions">
                <Button type="submit" label="Crear Agencia" icon="pi pi-plus" class="create-action-btn" />
              </div>
            </BaseForm>
          </div>
        </div>
        
      </div>
    </div>
  </div>

  <Dialog v-model:visible="visibleDetails" header="Información de la Agencia" :draggable="false" :modal="true" :style="{ width: '35rem' }">
    <div class="agency-details">
      <p><strong>ID Agencia:</strong> {{ selectedAgency?.id }}</p>
      <p><strong>Nombre:</strong> {{ selectedAgency?.name }}</p>
      <p><strong>Email Corporativo:</strong> {{ selectedAgency?.company_email || 'No especificado' }}</p>
      <p><strong>Número Fiscal:</strong> {{ selectedAgency?.tax_number || 'No especificado' }}</p>
      <p><strong>Fecha de creación:</strong> {{ new Date(selectedAgency?.created_at).toLocaleDateString('es-AR') }}</p>
      <p><strong>Dirección:</strong> {{ selectedAgency?.address || 'No especificada' }}</p>
      <p v-if="selectedAgency?.postal_code"><strong>Código Postal:</strong> {{ selectedAgency?.postal_code }}</p>
      <p v-if="selectedAgency?.city"><strong>Ciudad:</strong> {{ selectedAgency?.city?.name }}</p>
      <p v-if="selectedAgency?.state"><strong>Provincia:</strong> {{ selectedAgency?.state?.name }}</p>
      
      <div v-if="selectedAgency?.owner" class="owner-info-section">
        <h5>Propietario</h5>
        <p>{{ selectedAgency.owner.first_name }} {{ selectedAgency.owner.last_name }}</p>
      </div>
    </div>
  </Dialog>

  <Dialog v-model:visible="visibleEditDetails" header="Editar Agencia" :draggable="false" :modal="true" :style="{ width: '30rem' }">
    <EditAgencyForm :agency="selectedAgency.data" @saved="onAgencySaved" />
  </Dialog>

  <ConfirmDialog></ConfirmDialog>
</template>

<script setup>
import { Button, Column, DataTable, Dialog, Tag, ConfirmDialog } from 'primevue';
import { onMounted, ref } from 'vue';
import { useToast } from 'primevue/usetoast';
import { useConfirm } from 'primevue/useconfirm';
import api from '../../../services/api';
import AgencySearch from './AgencySearch.vue';
import EditAgencyForm from './EditAgencyForm.vue';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { AgencyNameField, EmailField, TaxNumberField, Location } from '@/js/components/common/form-fields';

const toast = useToast();
const confirm = useConfirm();

const agencies = ref([])

const selectedAgency = ref(null);
const visibleDetails = ref(false);
const visibleEditDetails = ref(false);

const viewDetails = (data) => {
  selectedAgency.value = data;
  console.log(selectedAgency);
  visibleDetails.value = true;
};

const editDetails = async (data) => {
  const res = await api.getAgency(data.id)
  
  selectedAgency.value = res.data;
  console.log(selectedAgency);
  visibleEditDetails.value = true;
};

const loadTableData = async () => {
  try {
    const response = await api.getAgencies();
    const rawData = response.data.data;

    if (!Array.isArray(rawData)) {
      throw new Error("Formato de respuesta de API inválido");
    }
    agencies.value = rawData;
  } catch (error) {
    console.error("Error cargando datos de tabla:", error);
  }
};

const confirmDelete = (agency) => {
  confirm.require({
    message: `¿Estás seguro que deseas eliminar la agencia "${agency.name}"?`,
    header: 'Confirmar Eliminación',
    icon: 'pi pi-exclamation-triangle',
    accept: () => deleteAgency(agency),
    acceptClass: 'p-button-danger'
  });
};

const deleteAgency = async (agency) => {
  try {
    await api.deleteAgency(agency.id);
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Agencia eliminada correctamente', life: 3000 });
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo eliminar la agencia', life: 3000 });
  }
};

const onAgencySaved = async () => {
  visibleEditDetails.value = false;
  await loadTableData();
};

const onFormSubmit = async (values) => {
  const payload = {
    name: values.agencyName,
    company_email: values.email,
    tax_number: values.taxNumber,
    address: values.address,
    postal_code: values.postalCode,
    city_id: values.city?.id,
    state_id: values.state?.id,
    neighborhood_id: values.neighborhood?.id,
  };
  try {
    await api.createAgency(payload);
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Agencia creada', life: 3000 });
    await loadTableData();
  } catch (error) {
    console.error('Error creating agency:', error);
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo crear la agencia', life: 3000 });
  }
};

onMounted(loadTableData);

</script>