<template>
  <div>
    <div class="container-fluid">
      <div class="row justify-content-center mb-3">
        <div class="col-10">
          <AgenciesSearch :agencies="agencies" @select="viewDetails" class="p-3" />
        </div>
      </div>
      <div class="row">
        <div class="col-12">
            <DataTable :value="agencies" paginator :rows="5" :rowsPerPageOptions="[5, 10, 20]" tableStyle="min-width: 50rem">
              <Column field="id" header="ID"></Column>
              <Column field="name" header="Nombre"></Column>
              <Column field="created_at" header="Fecha Creacion">
                <template #body="{ data }">
                  {{ new Date(data.created_at).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: '2-digit' }) }}
                </template>
              </Column>
            <Column class="w-24 text-end">
              <template #body="{ data }">
                <div class="d-flex justify-content-end gap-3">
                  <Button icon="pi pi-search" @click="viewDetails(data)" severity="secondary" rounded />
                </div>
              </template>
            </Column>
          </DataTable>
        </div>
      </div>
    </div>

    <Dialog v-model:visible="visibleDetails" header="Detalles Agencia" :draggable="false" :modal="true" :style="{ width: '30rem' }">
      <p><strong>ID:</strong> {{ selectedAgency?.id }}</p>
      <p><strong>Nombre:</strong> {{ selectedAgency?.name }}</p>
      <p><strong>Creada:</strong> {{ new Date(selectedAgency?.created_at).toLocaleDateString('es-AR') }}</p>
    </Dialog>
  </div>
</template>

<script setup>
import { Button, Column, DataTable, Dialog } from 'primevue';
import { onMounted, ref } from 'vue';
import api from '../../../services/api';
import AgenciesSearch from './AgenciesSearch.vue';

const agencies = ref(null)

const selectedAgency = ref(null);
const visibleDetails = ref(false);

const viewDetails = (data) => {
  selectedAgency.value = data;
  visibleDetails.value = true;
};

const loadTableData = async () => {
  try {
    const response = await api.getAgencies();
    const rawData = response.data.data;

    if (!Array.isArray(rawData)) {
      throw new Error("Invalid API response format");
    }

    agencies.value = rawData;
  } catch (error) {
    console.error("Error loading table data:", error);
  }
};

onMounted(loadTableData);


</script>