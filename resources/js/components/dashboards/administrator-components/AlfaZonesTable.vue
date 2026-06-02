<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      <div class="dashboard-body">

        <!-- Create Zone -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-plus"></i>
            <h3>Crear Nueva Zona</h3>
          </div>
          <div class="modern-card-body">
            <div class="create-form">
              <div class="form-row">
                <div class="field-wrap">
                  <FloatLabel variant="in">
                    <InputText id="create-name" v-model="createName" class="w-100" />
                    <label for="create-name">Nombre de la Zona</label>
                  </FloatLabel>
                  <Message v-if="createErrors.name" severity="error" size="small" variant="simple" class="mt-1">
                    {{ createErrors.name }}
                  </Message>
                </div>

                <div class="field-wrap">
                  <FloatLabel variant="in">
                    <AutoComplete
                      id="create-city"
                      v-model="createCity"
                      :suggestions="filteredCities"
                      @complete="searchCities"
                      @item-select="onCreateCitySelect"
                      @clear="onCreateCityClear"
                      :optionLabel="cityLabel"
                      :forceSelection="true"
                      class="w-100"
                    />
                    <label for="create-city">Ciudad</label>
                  </FloatLabel>
                </div>
              </div>

              <div v-if="createNeighborhoods.length" class="field-wrap">
                <FloatLabel variant="in">
                  <MultiSelect
                    inputId="create-neighborhoods"
                    v-model="createSelectedNeighborhoods"
                    :options="createNeighborhoods"
                    optionLabel="name"
                    placeholder=" "
                    display="chip"
                    class="w-100"
                    filter
                  />
                  <label for="create-neighborhoods">Barrios</label>
                </FloatLabel>
                <Message v-if="createErrors.neighborhoods" severity="error" size="small" variant="simple" class="mt-1">
                  {{ createErrors.neighborhoods }}
                </Message>
              </div>

              <div class="form-actions">
                <button @click="submitCreate" :disabled="isCreating" class="btn-primary create-action-btn">
                  <i class="pi pi-save"></i>
                  <span>Crear</span>
                  <i v-if="isCreating" class="pi pi-spin pi-spinner ml-2"></i>
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Zones Table -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-map"></i>
            <h3>Zonas Registradas</h3>
          </div>
          <div class="modern-card-body">
            <DataTable
              :value="zones"
              paginator
              :rows="20"
              :rowsPerPageOptions="[10, 20, 50]"
              tableStyle="min-width: 40rem"
              :loading="isTableLoading"
              filterDisplay="row"
              v-model:filters="filters"
              sortField="neighborhoods_count"
              :sortOrder="-1"
            >
              <Column field="id" header="ID" style="width: 70px" />

              <Column field="name" header="Nombre" :showFilterMenu="false">
                <template #filter="{ filterModel, filterCallback }">
                  <InputText v-model="filterModel.value" @input="filterCallback()" placeholder="Buscar..." size="small" />
                </template>
              </Column>

              <Column field="city.name" header="Ciudad" :showFilterMenu="false">
                <template #body="{ data }">{{ cityLabel(data.city) }}</template>
                <template #filter="{ filterModel, filterCallback }">
                  <InputText v-model="filterModel.value" @input="filterCallback()" placeholder="Buscar..." size="small" />
                </template>
              </Column>

              <Column field="neighborhoods_count" header="Barrios" style="width: 100px" sortable>
                <template #body="{ data }">
                  <span class="neighborhoods-count">{{ data.neighborhoods_count }}</span>
                </template>
              </Column>

              <Column header="Acciones" style="width: 100px">
                <template #body="{ data }">
                  <div class="table-actions">
                    <Button icon="pi pi-pencil" @click="openEdit(data)" class="table-action-btn edit-btn" v-tooltip="'Editar'" size="small" />
                    <Button icon="pi pi-trash" @click="confirmDelete(data)" class="table-action-btn delete-btn" v-tooltip="'Eliminar'" size="small" severity="danger" />
                  </div>
                </template>
              </Column>
            </DataTable>
          </div>
        </div>
      </div>
    </div>

    <!-- Edit Dialog -->
    <Dialog
      v-model:visible="editDialogVisible"
      header="Editar Zona"
      :draggable="false"
      :modal="true"
      :style="{ width: '40rem' }"
    >
      <div v-if="editingZone" class="edit-form">
        <div class="field-wrap mb-3">
          <FloatLabel variant="in">
            <InputText id="edit-name" v-model="editName" class="w-100" />
            <label for="edit-name">Nombre de la Zona</label>
          </FloatLabel>
          <Message v-if="editErrors.name" severity="error" size="small" variant="simple" class="mt-1">
            {{ editErrors.name }}
          </Message>
        </div>

        <div class="field-wrap mb-3">
          <FloatLabel variant="in">
            <MultiSelect
              inputId="edit-neighborhoods"
              v-model="editSelectedNeighborhoods"
              :options="editNeighborhoods"
              optionLabel="name"
              placeholder=" "
              display="chip"
              class="w-100"
              filter
              :loading="isLoadingEditNeighborhoods"
            />
            <label for="edit-neighborhoods">Barrios ({{ editingZone.city?.name }})</label>
          </FloatLabel>
          <Message v-if="editErrors.neighborhoods" severity="error" size="small" variant="simple" class="mt-1">
            {{ editErrors.neighborhoods }}
          </Message>
        </div>

        <div class="dialog-actions">
          <Button label="Cancelar" severity="secondary" @click="editDialogVisible = false" />
          <button @click="submitEdit" :disabled="isSaving" class="btn-primary create-action-btn">
            <i class="pi pi-save"></i>
            <span>Guardar</span>
            <i v-if="isSaving" class="pi pi-spin pi-spinner ml-2"></i>
          </button>
        </div>
      </div>
    </Dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { DataTable, Column, Button, Dialog, InputText, AutoComplete, FloatLabel, MultiSelect, Message } from 'primevue'
import { FilterMatchMode } from '@primevue/core/api'
import { useToast } from 'primevue/usetoast'
import { useConfirm } from 'primevue/useconfirm'
import { useCityStore } from '@/js/stores/city'
import { useStateStore } from '@/js/stores/state'
import api from '@/js/services/api'

const toast = useToast()
const confirm = useConfirm()
const cityStore = useCityStore()
const stateStore = useStateStore()

const cityLabel = (city) => {
  const state = stateStore.getStateById(city.state_id)
  return state ? `${city.name} - ${state.name}` : city.name
}

// ── Table ────────────────────────────────────────────────────────────────────

const zones = ref([])
const isTableLoading = ref(false)

const filters = ref({
  name:        { value: null, matchMode: FilterMatchMode.CONTAINS },
  'city.name': { value: null, matchMode: FilterMatchMode.CONTAINS },
})

const loadZones = async () => {
  isTableLoading.value = true
  try {
    const res = await api.getAlfaZones()
    zones.value = res.data.data
  } catch {
    toast.add({ severity: 'error', summary: 'Error', detail: 'Error al cargar las zonas', life: 3000 })
  } finally {
    isTableLoading.value = false
  }
}

// ── City autocomplete (shared by create form) ────────────────────────────────

const filteredCities = ref([])

const searchCities = (event) => {
  const query = event.query.toLowerCase()
  filteredCities.value = cityStore.cities
    .filter(c => cityLabel(c).toLowerCase().includes(query))
}

// ── Create form ───────────────────────────────────────────────────────────────

const createName = ref('')
const createCity = ref(null)
const createNeighborhoods = ref([])
const createSelectedNeighborhoods = ref([])
const createErrors = ref({})
const isCreating = ref(false)

const onCreateCitySelect = async (event) => {
  createSelectedNeighborhoods.value = []
  createNeighborhoods.value = []
  const res = await api.getNeighborhoodsByCity(event.value.id)
  createNeighborhoods.value = res.data.data
}

const onCreateCityClear = () => {
  createNeighborhoods.value = []
  createSelectedNeighborhoods.value = []
}

const validateCreate = () => {
  const errors = {}
  if (!createName.value.trim()) errors.name = 'El nombre es obligatorio'
  if (!createSelectedNeighborhoods.value.length) errors.neighborhoods = 'Seleccioná al menos un barrio'
  createErrors.value = errors
  return !Object.keys(errors).length
}

const submitCreate = async () => {
  if (!validateCreate() || isCreating.value) return
  isCreating.value = true
  try {
    await api.createAlfaZone({
      name:              createName.value.trim(),
      city_id:           createCity.value.id,
      neighborhood_ids:  createSelectedNeighborhoods.value.map(n => n.id),
    })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Zona creada correctamente', life: 3000 })
    createName.value = ''
    createCity.value = null
    createNeighborhoods.value = []
    createSelectedNeighborhoods.value = []
    createErrors.value = {}
    await loadZones()
  } catch {
    toast.add({ severity: 'error', summary: 'Error', detail: 'Error al crear la zona', life: 3000 })
  } finally {
    isCreating.value = false
  }
}

// ── Edit dialog ───────────────────────────────────────────────────────────────

const editDialogVisible = ref(false)
const editingZone = ref(null)
const editName = ref('')
const editNeighborhoods = ref([])
const editSelectedNeighborhoods = ref([])
const editErrors = ref({})
const isSaving = ref(false)
const isLoadingEditNeighborhoods = ref(false)

const openEdit = async (zone) => {
  editingZone.value = zone
  editName.value = zone.name
  editErrors.value = {}
  editSelectedNeighborhoods.value = []
  editNeighborhoods.value = []
  editDialogVisible.value = true

  isLoadingEditNeighborhoods.value = true
  try {
    const res = await api.getNeighborhoodsByCity(zone.city_id)
    editNeighborhoods.value = res.data.data
    editSelectedNeighborhoods.value = editNeighborhoods.value.filter(n => n.alfa_zone_id === zone.id)
  } finally {
    isLoadingEditNeighborhoods.value = false
  }
}

const validateEdit = () => {
  const errors = {}
  if (!editName.value.trim()) errors.name = 'El nombre es obligatorio'
  if (!editSelectedNeighborhoods.value.length) errors.neighborhoods = 'Seleccioná al menos un barrio'
  editErrors.value = errors
  return !Object.keys(errors).length
}

const submitEdit = async () => {
  if (!validateEdit() || isSaving.value) return
  isSaving.value = true
  try {
    await api.updateAlfaZone(editingZone.value.id, {
      name:             editName.value.trim(),
      neighborhood_ids: editSelectedNeighborhoods.value.map(n => n.id),
    })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Zona actualizada correctamente', life: 3000 })
    editDialogVisible.value = false
    await loadZones()
  } catch {
    toast.add({ severity: 'error', summary: 'Error', detail: 'Error al actualizar la zona', life: 3000 })
  } finally {
    isSaving.value = false
  }
}

// ── Delete ────────────────────────────────────────────────────────────────────

const confirmDelete = (zone) => {
  confirm.require({
    message: `¿Estás seguro de que deseas eliminar la zona "${zone.name}"? Los barrios asignados quedarán sin zona.`,
    header: 'Confirmar Eliminación',
    icon: 'pi pi-exclamation-triangle',
    rejectLabel: 'Cancelar',
    acceptLabel: 'Eliminar',
    rejectClass: 'p-button-secondary p-button-outlined',
    acceptClass: 'p-button-danger',
    accept: () => deleteZone(zone.id),
  })
}

const deleteZone = async (id) => {
  try {
    await api.deleteAlfaZone(id)
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Zona eliminada correctamente', life: 3000 })
    await loadZones()
  } catch {
    toast.add({ severity: 'error', summary: 'Error', detail: 'Error al eliminar la zona', life: 3000 })
  }
}

// ── Init ──────────────────────────────────────────────────────────────────────

onMounted(async () => {
  await cityStore.loadCities()
  await loadZones()
})
</script>

<style lang="scss" scoped>
.create-form,
.edit-form {
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1rem;

  @media (max-width: 768px) {
    grid-template-columns: 1fr;
  }
}

.field-wrap {
  display: flex;
  flex-direction: column;
}

:deep(.p-multiselect) {
  padding-block-start: 0.75rem !important;
  padding-block-end: 0.75rem !important;
}

:deep(.p-autocomplete-input) {
  width: 100%;
}


.form-actions {
  padding-top: 0.25rem;
}

.dialog-actions {
  display: flex;
  justify-content: flex-end;
  gap: 0.75rem;
  margin-top: 0.5rem;
}

.neighborhoods-count {
  font-weight: 600;
  color: #3291a1;
}

.table-actions {
  display: flex;
  gap: 0.5rem;
  justify-content: center;
}

.table-action-btn {
  width: 36px;
  height: 36px;
  border-radius: 8px;

  &.edit-btn {
    background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
    border: none;
    color: white;

    &:hover {
      transform: translateY(-2px);
      box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
    }
  }

  &.delete-btn:hover {
    transform: translateY(-2px);
  }
}

.create-action-btn {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1.5rem;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  border-radius: 8px;
  font-weight: 600;
  transition: all 0.3s ease;
  cursor: pointer;

  &:hover:not(:disabled) {
    transform: translateY(-2px);
    box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
  }

  &:disabled {
    opacity: 0.6;
    cursor: not-allowed;
    transform: none;
  }
}
</style>
