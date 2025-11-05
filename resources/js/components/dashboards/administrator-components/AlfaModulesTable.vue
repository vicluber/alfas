<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-th-large"></i>
          </div>
          <h1 class="dashboard-title">Gestión de Módulos Alfa</h1>
          <p class="dashboard-subtitle">Administra los módulos del sistema (Turismo, Cosmética, etc.)</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Create New Module Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-plus"></i>
            <h3>{{ editingModule ? 'Editar Módulo' : 'Crear Nuevo Módulo' }}</h3>
          </div>
          <div class="modern-card-body">
            <BaseForm 
              @submit="submitForm"
              class="module-form" 
              :reset-on-submit="false" 
              :initial-values="initialValues" 
              ref="formRef"
            >
              <TextField name="name" label="Nombre del Módulo" className="form-field" />
              
              <div class="form-row">
                <div class="form-field">
                  <PriceField name="client_price" label="Precio del Plan para Clientes" className="form-field" />
                  <small class="field-help">Precio del plan cuando lo compran clientes directamente</small>
                </div>
                
                <div class="form-field">
                  <PriceField name="agent_price" label="Precio del Plan para Agentes" className="form-field" />
                  <small class="field-help">Precio del plan cuando lo venden agentes a sus clientes</small>
                </div>
              </div>
              
              <div class="form-row">
                <div class="form-field">
                  <NumberField name="first_market_markup" label="Primer Markup de Marketplace (%)" className="form-field" />
                  <small class="field-help">Primer porcentaje de markup en el marketplace</small>
                </div>
                
                <div class="form-field">
                  <NumberField name="second_market_markup" label="Segundo Markup de Marketplace (%)" className="form-field" />
                  <small class="field-help">Segundo porcentaje de markup en el marketplace</small>
                </div>
              </div>
              
              <PriceField name="minimum_discount_threshold" label="Mínimo de Descuentos Requerido" className="form-field" />
              <small class="field-help">Monto mínimo en descuentos que debe ofrecer un negocio para poder publicar sus productos</small>
              
              <NumberField name="plan_duration" label="Duración del Plan (días)" className="form-field" />
              <small class="field-help">Número de días que dura un plan de este módulo (ej: 30, 60, 365)</small>
              
              <div class="form-actions">
                <button 
                  type="submit" 
                  :disabled="isLoading"
                  class="btn-primary create-action-btn"
                >
                  <i class="pi pi-save"></i>
                  <span>{{ editingModule ? 'Actualizar' : 'Crear' }}</span>
                  <i v-if="isLoading" class="pi pi-spin pi-spinner ml-2"></i>
                </button>
                <Button 
                  v-if="editingModule"
                  type="button" 
                  label="Cancelar"
                  @click="cancelEdit"
                  icon="pi pi-times"
                  class="btn-secondary"
                />
              </div>
            </BaseForm>
          </div>
        </div>

        <!-- Data Table Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-table"></i>
            <h3>Lista de Módulos Alfa</h3>
          </div>
          <div class="modern-card-body">
            <DataTable 
              :value="modules" 
              paginator 
              :rows="10" 
              :rowsPerPageOptions="[10, 20]" 
              tableStyle="min-width: 50rem"
              :loading="isTableLoading"
            >
              <Column field="id" header="ID" style="width: 80px"></Column>
              
              <Column field="name" header="Nombre del Módulo">
                <template #body="{ data }">
                  <span class="module-name">{{ data.name }}</span>
                </template>
              </Column>
              
              <Column field="client_price" header="Precio Cliente">
                <template #body="{ data }">
                  <span class="module-price">{{ data.client_price ? '$' + formatPrice(data.client_price) : '-' }}</span>
                </template>
              </Column>
              
              <Column field="agent_price" header="Precio Agente">
                <template #body="{ data }">
                  <span class="module-price">{{ data.agent_price ? '$' + formatPrice(data.agent_price) : '-' }}</span>
                </template>
              </Column>
              
              <Column field="first_market_markup" header="Primer Markup">
                <template #body="{ data }">
                  <span class="markup-value">{{ data.first_market_markup ? formatPrice(data.first_market_markup) + '%' : '-' }}</span>
                </template>
              </Column>
              
              <Column field="second_market_markup" header="Segundo Markup">
                <template #body="{ data }">
                  <span class="markup-value">{{ data.second_market_markup ? formatPrice(data.second_market_markup) + '%' : '-' }}</span>
                </template>
              </Column>
              
              <Column field="minimum_discount_threshold" header="Mínimo Descuentos">
                <template #body="{ data }">
                  <span class="threshold-value">${{ formatPrice(data.minimum_discount_threshold) }}</span>
                </template>
              </Column>
              
              <Column field="plan_duration" header="Duración Plan">
                <template #body="{ data }">
                  <span class="duration-value">{{ data.plan_duration ? data.plan_duration + ' días' : '-' }}</span>
                </template>
              </Column>

              <Column field="created_at" header="Fecha de Creación">
                <template #body="{ data }">
                  {{ formatDate(data.created_at) }}
                </template>
              </Column>

              <Column header="Acciones" style="width: 200px">
                <template #body="{ data }">
                  <div class="table-actions">
                    <Button 
                      icon="pi pi-pencil" 
                      @click="editModule(data)"
                      class="table-action-btn edit-btn"
                      v-tooltip="'Editar'"
                      size="small"
                    />
                    <Button 
                      icon="pi pi-trash" 
                      @click="confirmDelete(data)"
                      class="table-action-btn delete-btn"
                      v-tooltip="'Eliminar'"
                      size="small"
                      severity="danger"
                    />
                  </div>
                </template>
              </Column>
            </DataTable>
          </div>
        </div>
      </div>
    </div>

    <!-- Delete Confirmation Dialog -->
    <ConfirmDialog />
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { DataTable, Column, Button, InputText, ConfirmDialog } from 'primevue'
import { useToast } from 'primevue/usetoast'
import { useConfirm } from 'primevue/useconfirm'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { TextField, NumberField, PriceField } from '@/js/components/common/form-fields'
import api from '@/js/services/api'

const toast = useToast()
const confirm = useConfirm()

// Reactive data
const modules = ref([])
const isLoading = ref(false)
const isTableLoading = ref(false)
const editingModule = ref(null)

const formRef = ref(null)
const formErrors = ref({})

// Computed initial values for the form
const initialValues = computed(() => {
  if (editingModule.value) {
    return {
      name: editingModule.value.name || '',
      client_price: editingModule.value.client_price || '',
      agent_price: editingModule.value.agent_price || '',
      first_market_markup: editingModule.value.first_market_markup || '',
      second_market_markup: editingModule.value.second_market_markup || '',
      minimum_discount_threshold: editingModule.value.minimum_discount_threshold || '',
      plan_duration: editingModule.value.plan_duration || ''
    }
  }
  return {
    name: '',
    client_price: '',
    agent_price: '',
    first_market_markup: '',
    second_market_markup: '',
    minimum_discount_threshold: '',
    plan_duration: ''
  }
})

// Methods
const loadModules = async () => {
  isTableLoading.value = true
  try {
    const response = await api.getAlfaModules()
    modules.value = response.data.data || response.data
  } catch (error) {
    console.error('Error loading modules:', error)
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: 'Error al cargar los módulos', 
      life: 3000 
    })
  } finally {
    isTableLoading.value = false
  }
}

const submitForm = async (formValues) => {
  // Prevent double submission
  if (isLoading.value) {
    return
  }
  
  formErrors.value = {}
  isLoading.value = true
  try {
    if (editingModule.value) {
      await api.updateAlfaModule(editingModule.value.id, formValues)
      toast.add({ 
        severity: 'success', 
        summary: 'Éxito', 
        detail: 'Módulo actualizado correctamente', 
        life: 3000 
      })
    } else {
      await api.createAlfaModule(formValues)
      toast.add({ 
        severity: 'success', 
        summary: 'Éxito', 
        detail: 'Módulo creado correctamente', 
        life: 3000 
      })
    }
    
    // Reset form and reload data
    resetForm()
    await loadModules()
  } catch (error) {
    console.error('Error submitting form:', error)
    
    // Handle validation errors from server
    if (error.response?.data?.errors) {
      formErrors.value = error.response.data.errors
    } else {
      toast.add({ 
        severity: 'error', 
        summary: 'Error', 
        detail: editingModule.value ? 'Error al actualizar el módulo' : 'Error al crear el módulo', 
        life: 3000 
      })
    }
  } finally {
    isLoading.value = false
  }
}

const editModule = (module) => {
  editingModule.value = module
  // The form will be populated automatically via initialValues computed property
}

const cancelEdit = () => {
  resetForm()
}

const resetForm = () => {
  editingModule.value = null
  formErrors.value = {}
  
  // Form will reset automatically via initialValues computed property
  // when editingModule becomes null
}

const confirmDelete = (module) => {
  confirm.require({
    message: `¿Estás seguro de que deseas eliminar el módulo "${module.name}"?`,
    header: 'Confirmar Eliminación',
    icon: 'pi pi-exclamation-triangle',
    rejectLabel: 'Cancelar',
    acceptLabel: 'Eliminar',
    rejectClass: 'p-button-secondary p-button-outlined',
    acceptClass: 'p-button-danger',
    accept: () => deleteModule(module.id)
  })
}

const deleteModule = async (moduleId) => {
  try {
    await api.deleteAlfaModule(moduleId)
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Módulo eliminado correctamente', 
      life: 3000 
    })
    await loadModules()
  } catch (error) {
    console.error('Error deleting module:', error)
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: 'Error al eliminar el módulo', 
      life: 3000 
    })
  }
}

const formatDate = (dateString) => {
  if (!dateString) return '-'
  return new Date(dateString).toLocaleDateString('es-ES', {
    year: 'numeric',
    month: 'short',
    day: 'numeric'
  })
}

const formatPrice = (price) => {
  if (!price) return '0.00'
  return parseFloat(price).toFixed(2)
}

// Lifecycle
onMounted(() => {
  loadModules()
})
</script>

<style lang="scss" scoped>
.module-form {
  .form-row {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1rem;
    margin-bottom: 1.5rem;
    
    @media (max-width: 768px) {
      grid-template-columns: 1fr;
      gap: 0;
    }
  }
  
  .form-field {
    margin-bottom: 1.5rem;
    
    label {
      display: block;
      margin-bottom: 0.5rem;
      font-weight: 600;
      color: #2c3e50;
    }
  }

  .form-actions {
    display: flex;
    gap: 1rem;
    padding-top: 1rem;
  }
}

.module-name {
  font-weight: 600;
  color: #2c3e50;
}

.module-price {
  font-weight: 600;
  color: #3291a1;
  font-size: 1.1rem;
}

.markup-value {
  font-weight: 600;
  color: #e67e22;
  font-size: 1.1rem;
}

.threshold-value {
  font-weight: 600;
  color: #27ae60;
  font-size: 1.1rem;
}

.duration-value {
  font-weight: 600;
  color: #8e44ad;
  font-size: 1.1rem;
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
  
  &.delete-btn {
    &:hover {
      transform: translateY(-2px);
    }
  }
}

.field-error {
  color: #ef4444;
  font-size: 0.875rem;
  margin-top: 0.25rem;
  display: block;
}

.field-help {
  color: #6c757d;
  font-size: 0.875rem;
  margin-top: 0.25rem;
  display: block;
  font-style: italic;
}

.required {
  color: #ef4444;
  font-weight: bold;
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
}

.create-action-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
}

.create-action-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
  transform: none;
}
</style>