<script setup>
import { ref, onMounted } from 'vue';
import TreeTable from 'primevue/treetable';
import Column from 'primevue/column';
import Button from 'primevue/button';

const nodes = ref([]);

const { tableName, apiGetRequest, nodeFormatter } = defineProps({
  tableName: String,
  apiGetRequest: Function,
  nodeFormatter: Function,
});

const loadTableData = async () => {
  try {
    const response = await apiGetRequest();
    const rawData = response.data.data;

    if (!Array.isArray(rawData)) {
      throw new Error("Formato de respuesta de API inválido");
    }

    nodes.value = nodeFormatter(rawData);
  } catch (error) {
    console.error("Error cargando datos de tabla:", error);
  }
};

onMounted(loadTableData);

const viewRowDetails = (node) => {
  console.log("Viendo detalles de:", node.data);
};

const editRow = (node) => {
  console.log("Editando fila:", node.data);
};

const reloadTableData = () => {
  loadTableData();
};
</script>

<template>
  <div class="d-flex flex-column">
    <div class="p-3">
      <div class="btn-toolbar">
        <div class="btn-group me-2">
          <button type="button" class="btn btn-sm btn-outline-secondary">Compartir</button>
          <button type="button" class="btn btn-sm btn-outline-secondary">Exportar</button>
        </div>
        <button type="button" class="btn btn-sm btn-outline-secondary dropdown-toggle">
          <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-calendar">
            <rect x="3" y="4" width="18" height="18" rx="2" ry="2" />
            <line x1="16" y1="2" x2="16" y2="6" />
            <line x1="8" y1="2" x2="8" y2="6" />
            <line x1="3" y1="10" x2="21" y2="10" />
          </svg>
          Esta semana
        </button>
      </div>
    </div>

    <div>
      <TreeTable :value="nodes">
        <template #header>
          <div class="text-xl font-bold">{{ tableName }}</div>
        </template>

        <Column field="name" header="Nombre" expander />
        <Column field="size" header="Precio/Info">
          <template #body="{ node }">
            <span v-html="node.data.size" />
          </template>
        </Column>
        <Column field="type" header="Tipo" />
        <Column>
          <template #body="{ node }">
            <div class="flex flex-wrap gap-2">
              <Button type="button" icon="pi pi-search" rounded @click="viewRowDetails(node)" />
              <Button type="button" icon="pi pi-pencil" rounded severity="success" @click="editRow(node)" />
            </div>
          </template>
        </Column>

        <template #footer>
          <div class="flex justify-start">
            <Button icon="pi pi-refresh" label="Recargar" severity="warn" @click="reloadTableData" />
          </div>
        </template>
      </TreeTable>
    </div>
  </div>
</template>
