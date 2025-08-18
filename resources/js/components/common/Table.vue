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
  <div class="modern-table-container">
    <!-- Table Header -->
    <div class="table-header">
      <div class="header-title">
        <h2 class="table-title">{{ tableName }}</h2>
        <p class="table-subtitle">Gestiona y visualiza la información de manera eficiente</p>
      </div>
      
      <div class="header-actions">
        <div class="action-buttons">
          <button class="action-btn secondary">
            <i class="pi pi-share-alt"></i>
            <span>Compartir</span>
          </button>
          <button class="action-btn secondary">
            <i class="pi pi-download"></i>
            <span>Exportar</span>
          </button>
          <button class="action-btn primary">
            <i class="pi pi-calendar"></i>
            <span>Esta semana</span>
            <i class="pi pi-chevron-down"></i>
          </button>
        </div>
      </div>
    </div>

    <!-- Table Content -->
    <div class="table-content">
      <div class="table-wrapper">
        <TreeTable :value="nodes" class="modern-tree-table">
          <Column field="name" header="Nombre" expander class="name-column" />
          <Column field="size" header="Precio/Info" class="info-column">
            <template #body="{ node }">
              <div class="info-content" v-html="node.data.size" />
            </template>
          </Column>
          <Column field="type" header="Tipo" class="type-column" />
          <Column class="actions-column">
            <template #header>
              <span class="actions-header">Acciones</span>
            </template>
            <template #body="{ node }">
              <div class="table-actions">
                <button class="table-action-btn view" @click="viewRowDetails(node)" title="Ver detalles">
                  <i class="pi pi-eye"></i>
                </button>
                <button class="table-action-btn edit" @click="editRow(node)" title="Editar">
                  <i class="pi pi-pencil"></i>
                </button>
              </div>
            </template>
          </Column>
        </TreeTable>
      </div>
    </div>

    <!-- Table Footer -->
    <div class="table-footer">
      <button class="refresh-btn" @click="reloadTableData">
        <i class="pi pi-refresh"></i>
        <span>Recargar Datos</span>
      </button>
    </div>
  </div>
</template>

<style scoped>
/* Main Container */
.modern-table-container {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  margin: 1rem 0;
}

/* Table Header */
.table-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  padding: 2rem;
  display: flex;
  justify-content: space-between;
  align-items: center;
  position: relative;
  overflow: hidden;
}

.table-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="table-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1" fill="rgba(255,255,255,0.1)"/><circle cx="5" cy="5" r="0.5" fill="rgba(255,255,255,0.05)"/></pattern></defs><rect width="100" height="100" fill="url(%23table-pattern)"/></svg>');
  opacity: 0.3;
}

.header-title {
  position: relative;
  z-index: 1;
}

.table-title {
  font-size: 1.75rem;
  font-weight: 700;
  margin: 0 0 0.5rem 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

.table-subtitle {
  font-size: 1rem;
  opacity: 0.9;
  margin: 0;
  text-shadow: 0 1px 5px rgba(0, 0, 0, 0.1);
}

.header-actions {
  position: relative;
  z-index: 1;
}

.action-buttons {
  display: flex;
  gap: 0.75rem;
  flex-wrap: wrap;
}

.action-btn {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1rem;
  border: none;
  border-radius: 10px;
  font-size: 0.9rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.action-btn.secondary {
  background: rgba(255, 255, 255, 0.15);
  color: white;
  border: 1px solid rgba(255, 255, 255, 0.3);
}

.action-btn.secondary:hover {
  background: rgba(255, 255, 255, 0.25);
  transform: translateY(-2px);
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.2);
}

.action-btn.primary {
  background: rgba(255, 215, 0, 0.2);
  color: white;
  border: 1px solid rgba(255, 215, 0, 0.4);
}

.action-btn.primary:hover {
  background: rgba(255, 215, 0, 0.3);
  transform: translateY(-2px);
  box-shadow: 0 4px 15px rgba(255, 215, 0, 0.3);
}

/* Table Content */
.table-content {
  padding: 0;
}

.table-wrapper {
  overflow-x: auto;
}

/* TreeTable Styling */
:deep(.modern-tree-table) {
  border: none;
  border-radius: 0;
}

:deep(.modern-tree-table .p-treetable-thead) {
  background: #f8f9fa;
}

:deep(.modern-tree-table .p-treetable-thead > tr > th) {
  background: #f8f9fa;
  color: #495057;
  font-weight: 600;
  font-size: 0.9rem;
  text-transform: uppercase;
  letter-spacing: 0.5px;
  padding: 1.25rem 1rem;
  border-bottom: 2px solid #e9ecef;
  border-left: none;
  border-right: none;
  border-top: none;
}

:deep(.modern-tree-table .p-treetable-tbody > tr) {
  transition: all 0.3s ease;
  border-bottom: 1px solid #f1f3f4;
}

:deep(.modern-tree-table .p-treetable-tbody > tr:hover) {
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.1);
}

:deep(.modern-tree-table .p-treetable-tbody > tr > td) {
  padding: 1rem;
  border: none;
  font-size: 0.95rem;
  color: #495057;
}

/* Column Specific Styling */
.info-content {
  font-weight: 500;
}

.actions-header {
  text-align: center;
  display: block;
  width: 100%;
}

/* Table Actions */
.table-actions {
  display: flex;
  gap: 0.5rem;
  justify-content: center;
}

.table-action-btn {
  width: 36px;
  height: 36px;
  border: none;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.3s ease;
  font-size: 0.9rem;
}

.table-action-btn.view {
  background: linear-gradient(135deg, #6c757d 0%, #495057 100%);
  color: white;
}

.table-action-btn.view:hover {
  background: linear-gradient(135deg, #495057 0%, #343a40 100%);
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(108, 117, 125, 0.3);
}

.table-action-btn.edit {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
}

.table-action-btn.edit:hover {
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
}

/* Table Footer */
.table-footer {
  padding: 1.5rem 2rem;
  background: #f8f9fa;
  border-top: 1px solid #e9ecef;
  display: flex;
  justify-content: flex-start;
}

.refresh-btn {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.75rem 1.5rem;
  background: linear-gradient(135deg, #ffc107 0%, #e3a000 100%);
  color: white;
  border: none;
  border-radius: 10px;
  font-size: 0.95rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 4px 12px rgba(255, 193, 7, 0.3);
}

.refresh-btn:hover {
  background: linear-gradient(135deg, #e3a000 0%, #d39e00 100%);
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(255, 193, 7, 0.4);
}

/* Tree Expander Styling */
:deep(.modern-tree-table .p-treetable-toggler) {
  width: 2rem;
  height: 2rem;
  border-radius: 6px;
  background: #e9ecef;
  border: none;
  color: #495057;
  transition: all 0.3s ease;
}

:deep(.modern-tree-table .p-treetable-toggler:hover) {
  background: #3291a1;
  color: white;
  transform: scale(1.1);
}

/* Responsive Design */
@media (max-width: 1024px) {
  .table-header {
    flex-direction: column;
    gap: 1.5rem;
    text-align: center;
  }
  
  .action-buttons {
    justify-content: center;
  }
  
  .table-title {
    font-size: 1.5rem;
  }
}

@media (max-width: 768px) {
  .table-header {
    padding: 1.5rem;
  }
  
  .table-title {
    font-size: 1.3rem;
  }
  
  .table-subtitle {
    font-size: 0.9rem;
  }
  
  .action-buttons {
    flex-direction: column;
    width: 100%;
  }
  
  .action-btn {
    justify-content: center;
    padding: 0.875rem 1rem;
  }
  
  :deep(.modern-tree-table .p-treetable-thead > tr > th) {
    padding: 1rem 0.75rem;
    font-size: 0.8rem;
  }
  
  :deep(.modern-tree-table .p-treetable-tbody > tr > td) {
    padding: 0.875rem 0.75rem;
    font-size: 0.9rem;
  }
  
  .table-actions {
    flex-direction: column;
  }
  
  .table-action-btn {
    width: 32px;
    height: 32px;
    font-size: 0.8rem;
  }
  
  .table-footer {
    padding: 1.25rem 1.5rem;
  }
}

@media (max-width: 480px) {
  .table-header {
    padding: 1.25rem;
  }
  
  .table-title {
    font-size: 1.2rem;
  }
  
  .refresh-btn {
    width: 100%;
    justify-content: center;
  }
}
</style>
