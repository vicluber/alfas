<template>
  <div class="container-fluid">
    <div class="row justify-content-center mb-3">
      <div class="col-6">
        <PeopleSearch :people="people" @select="viewDetails" />
      </div>
    </div>
    <div class="row">
      <div class="col-12">
        <DataTable :value="people" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
          <Column field="id" header="ID"></Column>
          <Column header="Nombre">
            <template #body="{ data }">
              {{ data.last_name }} {{ data.first_name }}
            </template>
          </Column>

          <Column header="Rol">
            <template #body="{ data }">
                <Tag :value="data.user?.role ?? 'Sin usuario'" :severity="getSeverity(data.user?.role)" />
            </template>
          </Column>

          <Column field="created_at" header="Fecha Creacion">
            <template #body="{ data }">
              {{ new Date(data.created_at).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: '2-digit' }) }}
            </template>
          </Column>

          <Column class="w-24 text-end">
            <template #body="{ data }">
              <div class="d-flex justify-content-end gap-3">
                <Button icon="pi pi-search" @click="viewDetails(data)" severity="secondary" rounded />
                <Button icon="pi pi-pencil" @click="editDetails(data)" severity="success" rounded />
              </div>
            </template>
          </Column>
        </DataTable>
      </div>
    </div>
  </div>

  <Dialog v-model:visible="visibleDetails" header="Informacion personal" :draggable="false" :modal="true" :style="{ width: '30rem' }">
    <p><strong>ID Persona:</strong> {{ selectedPerson?.id }}</p>
    <p><strong>Nombre completo:</strong> {{ selectedPerson?.last_name }} {{ selectedPerson?.first_name }}</p>
    <p><strong>Fecha de creacion:</strong> {{ new Date(selectedPerson?.created_at).toLocaleDateString('es-AR') }}</p>
    <p><strong>CUIL:</strong> {{ selectedPerson?.tax_number }}</p>
    <p><strong>Direccion:</strong> {{ selectedPerson?.address }}</p>

    <div v-if="selectedPerson?.user">
      <hr>
      <h5 class="mb-3">Informacion de Usuario</h5>
      <p><strong>ID Usuario:</strong> {{ selectedPerson?.user?.id }}</p>
      <p><strong>Email:</strong> {{ selectedPerson?.user?.email }}</p>
      <p><strong>Rol:</strong> {{ selectedPerson?.user?.role }}</p>
    </div>
  </Dialog>

  <Dialog v-model:visible="visibleEditDetails" header="Editar Persona" :draggable="false" :modal="true" :style="{ width: '30rem' }">
    <EditPersonForm :person="selectedPerson.data" />
  </Dialog>
  
</template>

<script setup>
import { Button, Column, DataTable, Dialog, Tag } from 'primevue';
import { onMounted, ref } from 'vue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { resolver } from '@/js/validations/formValidations';
import api from '../../../services/api';
import PeopleSearch from './PeopleSearch.vue';
import EditPersonForm from './EditPersonForm.vue';

const people = ref(null)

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

const roles = [
  { label: 'Admin', value: 'admin' },
  { label: 'User', value: 'user' },
  { label: 'Manager', value: 'manager' },
  { label: 'Guest', value: 'guest' },
];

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

const onFormSubmit = (form) => {
  console.log('Formulario enviado:', form)
  if(!form.valid){
    return;
  }

  const formValues = {};
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }
  console.log(formValues)
  try{
    // const saleResponse = api.createPlanSale(formValues);
    console.log('Venta creada:', saleResponse);
  }
  catch (err){
    console.error(err.respose?.data?.message);
  }
}

const loadTableData = async () => {
  try {
    const response = await api.getPeople();
    const rawData = response.data.data;

    if (!Array.isArray(rawData)) {
      throw new Error("Invalid API response format");
    }
    people.value = rawData;
  } catch (error) {
    console.error("Error loading table data:", error);
  }
};

onMounted(loadTableData);

</script>