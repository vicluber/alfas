<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-shop"></i>
          </div>
          <h1 class="dashboard-title">Gestión de Negocios</h1>
          <p class="dashboard-subtitle">Administra los negocios y sus datos comerciales</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Search Section -->
        <div class="modern-card business-search-section">
          <div class="modern-card-header">
            <i class="pi pi-search"></i>
            <h3>Buscar Negocio</h3>
          </div>
          <div class="modern-card-body">
            <BusinessSearch :businesses="businesses" @select="viewDetails" />
          </div>
        </div>

        <!-- Data Table Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-table"></i>
            <h3>Lista de Negocios</h3>
          </div>
          <div class="modern-card-body">
            <DataTable :value="businesses" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
              <Column field="id" header="ID"></Column>
              
              <Column header="Nombre">
                <template #body="{ data }">
                  {{ data.name }}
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

        <!-- Create Business Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-plus-circle"></i>
            <h3>Crear Nuevo Negocio</h3>
          </div>
          <div class="modern-card-body">
            <BaseForm @submit="onFormSubmit" autocomplete="off">
              <div class="form-row">
                <BusinessNameField />
                <TaxNumberField />
                <Location />
              </div>
              <div class="form-actions">
                <Button type="submit" label="Crear Negocio" icon="pi pi-plus" class="create-action-btn" />
              </div>
            </BaseForm>
          </div>
        </div>
        
      </div>
    </div>
  </div>

  <Dialog v-model:visible="visibleDetails" header="Información del Negocio" :draggable="false" :modal="true" :style="{ width: '35rem' }">
    <div class="business-details">
      <p><strong>ID Negocio:</strong> {{ selectedBusiness?.id }}</p>
      <p><strong>Nombre:</strong> {{ selectedBusiness?.name }}</p>
      <p><strong>Número Fiscal:</strong> {{ selectedBusiness?.tax_number || 'No especificado' }}</p>
      <p><strong>Fecha de creación:</strong> {{ new Date(selectedBusiness?.created_at).toLocaleDateString('es-AR') }}</p>
      <p><strong>Dirección:</strong> {{ selectedBusiness?.address || 'No especificada' }}</p>
      <p v-if="selectedBusiness?.postal_code"><strong>Código Postal:</strong> {{ selectedBusiness?.postal_code }}</p>
      <p v-if="selectedBusiness?.city"><strong>Ciudad:</strong> {{ selectedBusiness?.city?.name }}</p>
      <p v-if="selectedBusiness?.state"><strong>Provincia:</strong> {{ selectedBusiness?.state?.name }}</p>
      
      <div v-if="selectedBusiness?.people?.length > 0" class="people-info-section">
        <h5>Personas Asociadas</h5>
        <ul class="people-list">
          <li v-for="person in selectedBusiness.people" :key="person.id">
            {{ person.first_name }} {{ person.last_name }}
          </li>
        </ul>
      </div>
    </div>
  </Dialog>

  <Dialog v-model:visible="visibleEditDetails" header="Editar Negocio" :draggable="false" :modal="true" :style="{ width: '30rem' }">
    <EditBusinessForm :business="selectedBusiness.data" @saved="onBusinessSaved" />
  </Dialog>

  <ConfirmDialog></ConfirmDialog>
</template>

<script setup>
import { Button, Column, DataTable, Dialog, Tag, ConfirmDialog } from 'primevue';
import { onMounted, ref } from 'vue';
import { useToast } from 'primevue/usetoast';
import { useConfirm } from 'primevue/useconfirm';
import api from '../../../services/api';
import BusinessSearch from './BusinessSearch.vue';
import EditBusinessForm from './EditBusinessForm.vue';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { BusinessNameField, TaxNumberField, Location } from '@/js/components/common/form-fields';

const toast = useToast();
const confirm = useConfirm();

const businesses = ref([])

const selectedBusiness = ref(null);
const visibleDetails = ref(false);
const visibleEditDetails = ref(false);

const viewDetails = (data) => {
  selectedBusiness.value = data;
  console.log(selectedBusiness);
  visibleDetails.value = true;
};

const editDetails = async (data) => {
  const res = await api.getBusiness(data.id)
  
  selectedBusiness.value = res.data;
  console.log(selectedBusiness);
  visibleEditDetails.value = true;
};

const loadTableData = async () => {
  try {
    const response = await api.getBusinesses();
    const rawData = response.data.data;

    if (!Array.isArray(rawData)) {
      throw new Error("Formato de respuesta de API inválido");
    }
    businesses.value = rawData;
  } catch (error) {
    console.error("Error cargando datos de tabla:", error);
  }
};

const confirmDelete = (business) => {
  confirm.require({
    message: `¿Estás seguro que deseas eliminar el negocio "${business.name}"?`,
    header: 'Confirmar Eliminación',
    icon: 'pi pi-exclamation-triangle',
    accept: () => deleteBusiness(business),
    acceptClass: 'p-button-danger'
  });
};

const deleteBusiness = async (business) => {
  try {
    await api.deleteBusiness(business.id);
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Negocio eliminado correctamente', life: 3000 });
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo eliminar el negocio', life: 3000 });
  }
};

const onBusinessSaved = async () => {
  visibleEditDetails.value = false;
  await loadTableData();
};

const onFormSubmit = async (values) => {
  const payload = {
    name: values.businessName,
    tax_number: values.taxNumber,
    address: values.address,
    postal_code: values.postalCode,
    city_id: values.city?.id,
    state_id: values.state?.id,
    neighborhood_id: values.neighborhood?.id,
  };
  try {
    await api.createBusiness(payload);
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Negocio creado', life: 3000 });
    await loadTableData();
  } catch (error) {
    console.error('Error creating business:', error);
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo crear el negocio', life: 3000 });
  }
};

onMounted(loadTableData);

</script>