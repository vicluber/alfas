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
        
        <!-- Search Section -->
        <div class="modern-card people-search-section">
          <div class="modern-card-header">
            <i class="pi pi-search"></i>
            <h3>Buscar Persona</h3>
          </div>
          <div class="modern-card-body">
            <PeopleSearch :people="people" @select="viewDetails" />
          </div>
        </div>

        <!-- Data Table Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-table"></i>
            <h3>Lista de Personas</h3>
          </div>
          <div class="modern-card-body">
            <DataTable :value="people" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
              <Column field="id" header="ID"></Column>
              <Column header="Nombre">
                <template #body="{ data }">
                  {{ data.last_name }} {{ data.first_name }}
                </template>
              </Column>

              <Column header="Rol">
                <template #body="{ data }">
                    <Tag :value="getRoleLabel(data.user?.role) ?? 'Sin usuario'" :severity="getSeverity(data.user?.role)" />
                </template>
              </Column>

              <Column header="Negocio">
                <template #body="{ data }">
                  <span v-if="data.business">{{ data.business.name }}</span>
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column header="Agencia">
                <template #body="{ data }">
                  <span v-if="data.agency">{{ data.agency.name }}</span>
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column field="created_at" header="Fecha Creacion">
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

        <!-- Create Person Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-user-plus"></i>
            <h3>Crear Nueva Persona</h3>
          </div>
          <div class="modern-card-body">
            <BaseForm @submit="onFormSubmit" autocomplete="off">
              <div class="form-row">
                <FirstNameField />
                <LastNameField />
              </div>
              <Location />
              <div class="form-actions">
                <Button type="submit" label="Crear Persona" icon="pi pi-plus" class="create-action-btn" />
              </div>
            </BaseForm>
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
          <p><strong>Direccion:</strong> {{ selectedPerson?.address }}</p>
          <p v-if="selectedPerson?.postal_code"><strong>Código Postal:</strong> {{ selectedPerson?.postal_code }}</p>
          <p v-if="selectedPerson?.city"><strong>Ciudad:</strong> {{ selectedPerson?.city?.name }}</p>
          <p v-if="selectedPerson?.state"><strong>Provincia:</strong> {{ selectedPerson?.state?.name }}</p>
          <p v-if="selectedPerson?.business"><strong>Negocio:</strong> {{ selectedPerson?.business?.name }}</p>
          <p v-if="selectedPerson?.agency"><strong>Agencia:</strong> {{ selectedPerson?.agency?.name }}</p>

          <div v-if="selectedPerson?.user" class="user-info-section">
            <h5>Informacion de Usuario</h5>
            <p><strong>ID Usuario:</strong> {{ selectedPerson?.user?.id }}</p>
            <p><strong>Email:</strong> {{ selectedPerson?.user?.email }}</p>
            <p><strong>Rol:</strong> {{ getRoleLabel(selectedPerson?.user?.role) }}</p>
          </div>
        </div>
      </Dialog>

      <Dialog v-model:visible="visibleEditDetails" header="Editar Persona" :draggable="false" :modal="true" :style="{ width: '30rem' }">
        <EditPersonForm :person="selectedPerson.data" @saved="onPersonSaved" />
      </Dialog>

  <ConfirmDialog></ConfirmDialog>
</template>

<script setup>
import { Button, Column, DataTable, Dialog, Tag, ConfirmDialog } from 'primevue';
import { onMounted, ref } from 'vue';
import { useToast } from 'primevue/usetoast';
import { useConfirm } from 'primevue/useconfirm';
import api from '../../../services/api';
import PeopleSearch from './PeopleSearch.vue';
import EditPersonForm from './EditPersonForm.vue';
import { roles, getRoleLabel } from '../../../enums/roles';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { FirstNameField, LastNameField, Location } from '@/js/components/common/form-fields';

const toast = useToast();
const confirm = useConfirm();

const people = ref([])

const selectedPerson = ref(null);
const visibleDetails = ref(false);
const visibleEditDetails = ref(false);

const viewDetails = (data) => {
  selectedPerson.value = data;
  console.log(selectedPerson);
  visibleDetails.value = true;
};

const editDetails = async (data) => {
  const res = await api.getPerson(data.id)
  
  selectedPerson.value = res.data;
  console.log(selectedPerson);
  visibleEditDetails.value = true;
};

const getSeverity = (role) => {
  switch (role) {
    case 'admin':
      return 'success';
    case undefined:
    case null:
    case '':
      return 'secondary';
    default:
      return 'info';
  }
};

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

const onPersonSaved = async () => {
  visibleEditDetails.value = false;
  await loadTableData();
};

const onFormSubmit = async (values) => {
  const payload = {
    first_name: values.firstName,
    last_name: values.lastName,
    address: values.address,
    postal_code: values.postalCode,
    city_id: values.city?.id,
    state_id: values.state?.id,
  };
  try {
    await api.createPerson(payload);
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Persona creada', life: 3000 });
    await loadTableData();
  } catch (error) {
    console.error('Error creating person:', error);
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo crear la persona', life: 3000 });
  }
};

onMounted(loadTableData);

</script>