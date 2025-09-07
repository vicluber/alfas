<template>
  <div class="dashboard-container">
    <div class="dashboard-background">
      <div class="dashboard-content">
        
        <!-- Header Section -->
        <div class="dashboard-header">
          <div class="dashboard-header-content">
            <div class="dashboard-header-icon">
              <i class="pi pi-map-marker"></i>
            </div>
            <h1 class="dashboard-title">Asignación de Módulos</h1>
            <p class="dashboard-subtitle">Asigna módulos alfa a estados, ciudades y barrios</p>
          </div>
        </div>

        <!-- Main Content -->
        <div class="dashboard-body">
          
          <!-- Create Assignment Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-plus-circle"></i>
              <h3>Nueva Asignación</h3>
            </div>
            <div class="modern-card-body">
              <BaseForm @submit="onCreateAssignment" :validation-schema="assignmentSchema">
                <div class="form-row">
                  <div class="form-group">
                    <AlfaModuleField />
                  </div>
                </div>
                
                <div class="form-row">
                  <div class="form-group">
                    <div class="col-12 mb-3">
                      <FloatLabel variant="in">
                        <Select
                          v-model="selectedPlaceType"
                          :options="placeTypes"
                          optionLabel="label"
                          optionValue="value"
                          class="w-100"
                          inputId="place_type_in_label"
                        />
                        <label for="place_type_in_label">Tipo de Lugar</label>
                      </FloatLabel>
                    </div>
                  </div>
                </div>

                <div class="form-row" v-if="selectedPlaceType">
                  <div class="form-group">
                    <StatesSelect v-if="selectedPlaceType === 'state'" />
                    <CitiesSelect v-else-if="selectedPlaceType === 'city'" />
                    <NeighborhoodsSelect v-else-if="selectedPlaceType === 'neighborhood'" />
                  </div>
                </div>
                
                <div class="form-actions">
                  <Button 
                    type="submit" 
                    label="Crear Asignación" 
                    icon="pi pi-check"
                    class="create-action-btn"
                    :loading="isCreating"
                  />
                </div>
              </BaseForm>
            </div>
          </div>

          <!-- Assignments List -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-list"></i>
              <h3>Asignaciones Existentes</h3>
            </div>
            <div class="modern-card-body">
              <DataTable 
                :value="assignments" 
                paginator 
                :rows="15" 
                :rowsPerPageOptions="[15, 30, 50]"
                tableStyle="min-width: 50rem"
                :loading="isLoading"
              >
                <Column field="alfa_module_name" header="Módulo" sortable></Column>
                <Column field="place_type" header="Tipo de Lugar" sortable></Column>
                <Column field="place_name" header="Lugar" sortable></Column>
                <Column header="Acciones">
                  <template #body="{ data }">
                    <Button
                      icon="pi pi-trash"
                      severity="danger"
                      size="small"
                      @click="confirmDelete(data)"
                      :loading="isDeleting && deletingId === data.id"
                    />
                  </template>
                </Column>
              </DataTable>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { Select, DataTable, Column, Button, FloatLabel } from 'primevue'
import BaseForm from '@/js/components/common/BaseForm.vue'
import AlfaModuleField from '@/js/components/common/form-fields/AlfaModuleField.vue'
import StatesSelect from '@/js/components/common/form-fields/StatesSelect.vue'
import CitiesSelect from '@/js/components/common/form-fields/CitiesSelect.vue'
import NeighborhoodsSelect from '@/js/components/common/form-fields/NeighborhoodsSelect.vue'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'
import * as yup from 'yup'

const toast = useToast()

// Form data
const selectedPlaceType = ref('')
const assignments = ref([])
const isLoading = ref(false)
const isCreating = ref(false)
const isDeleting = ref(false)
const deletingId = ref(null)

const placeTypes = [
  { label: 'Estado/Provincia', value: 'state' },
  { label: 'Ciudad', value: 'city' },
  { label: 'Barrio', value: 'neighborhood' }
]

const assignmentSchema = yup.object({
  alfa_module: yup.number().required('El módulo es requerido')
})

const loadAssignments = async () => {
  isLoading.value = true
  try {
    const response = await api.getModuleAssignments()
    assignments.value = response.data
  } catch (error) {
    console.error('Error loading assignments:', error)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudieron cargar las asignaciones',
      life: 3000
    })
  } finally {
    isLoading.value = false
  }
}

const onCreateAssignment = async (values) => {
  if (!selectedPlaceType.value) {
    toast.add({
      severity: 'warn',
      summary: 'Advertencia',
      detail: 'Debes seleccionar un tipo de lugar',
      life: 3000
    })
    return
  }

  // Get the place ID based on the selected place type
  let placeId = null
  if (selectedPlaceType.value === 'state' && values.state) {
    placeId = values.state.id
  } else if (selectedPlaceType.value === 'city' && values.city) {
    placeId = values.city.id
  } else if (selectedPlaceType.value === 'neighborhood' && values.neighborhood) {
    placeId = values.neighborhood.id
  }

  if (!placeId) {
    toast.add({
      severity: 'warn',
      summary: 'Advertencia', 
      detail: 'Debes seleccionar un lugar válido',
      life: 3000
    })
    return
  }

  const assignmentData = {
    alfa_module_id: values.alfa_module,
    place_type: selectedPlaceType.value,
    place_id: placeId
  }

  isCreating.value = true
  try {
    await api.createModuleAssignment(assignmentData)
    
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Asignación creada correctamente',
      life: 3000
    })
    
    // Reset form and reload data
    selectedPlaceType.value = ''
    await loadAssignments()
  } catch (error) {
    console.error('Error creating assignment:', error)
    const errorMessage = error.response?.data?.error || 'No se pudo crear la asignación'
    toast.add({
      severity: 'error',
      summary: 'Error', 
      detail: errorMessage,
      life: 3000
    })
  } finally {
    isCreating.value = false
  }
}

const confirmDelete = async (assignment) => {
  if (confirm('¿Estás seguro de que deseas eliminar esta asignación?')) {
    await deleteAssignment(assignment)
  }
}

const deleteAssignment = async (assignment) => {
  isDeleting.value = true
  deletingId.value = assignment.id
  try {
    await api.deleteModuleAssignment(assignment.id)
    
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Asignación eliminada correctamente',
      life: 3000
    })
    
    await loadAssignments()
  } catch (error) {
    console.error('Error deleting assignment:', error)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo eliminar la asignación', 
      life: 3000
    })
  } finally {
    isDeleting.value = false
    deletingId.value = null
  }
}

onMounted(() => {
  loadAssignments()
})
</script>

<style lang="scss" scoped>
.form-row {
  margin-bottom: 1.5rem;
}

.form-group {
  display: flex;
  flex-direction: column;
}

.form-label {
  font-weight: 600;
  color: #495057;
  margin-bottom: 0.5rem;
}

.form-actions {
  margin-top: 2rem;
  padding-top: 1.5rem;
  border-top: 1px solid #e9ecef;
}
</style>