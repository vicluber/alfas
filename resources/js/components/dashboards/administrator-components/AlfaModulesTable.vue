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
            <form @submit.prevent="submitForm" class="module-form">
              <div class="form-field">
                <label for="moduleName">Nombre del Módulo</label>
                <InputText
                  id="moduleName"
                  v-model="formData.name"
                  placeholder="Ej: Turismo, Cosmética, Gastronomía"
                  :class="{ 'p-invalid': formErrors.name }"
                  class="form-input"
                />
                <small v-if="formErrors.name" class="field-error">{{ formErrors.name }}</small>
              </div>
              
              <div class="form-row">
                <div class="form-field">
                  <label for="clientPrice">Precio del Plan para Clientes ($)</label>
                  <InputText
                    id="clientPrice"
                    v-model="formData.client_price"
                    type="number"
                    step="0.01"
                    min="0"
                    placeholder=""
                    :class="{ 'p-invalid': formErrors.client_price }"
                    class="form-input"
                  />
                  <small v-if="formErrors.client_price" class="field-error">{{ formErrors.client_price }}</small>
                  <small class="field-help">Precio del plan cuando lo compran clientes directamente</small>
                </div>
                
                <div class="form-field">
                  <label for="agentPrice">Precio del Plan para Agentes ($)</label>
                  <InputText
                    id="agentPrice"
                    v-model="formData.agent_price"
                    type="number"
                    step="0.01"
                    min="0"
                    placeholder=""
                    :class="{ 'p-invalid': formErrors.agent_price }"
                    class="form-input"
                  />
                  <small v-if="formErrors.agent_price" class="field-error">{{ formErrors.agent_price }}</small>
                  <small class="field-help">Precio del plan cuando lo venden agentes a sus clientes</small>
                </div>
              </div>
              
              <div class="form-row">
                <div class="form-field">
                  <label for="firstMarketMarkup">Primer Markup de Marketplace (%)</label>
                  <div class="percentage-input-container">
                    <InputText
                      id="firstMarketMarkup"
                      v-model="formData.first_market_markup"
                      type="number"
                      step="0.01"
                      min="0"
                      max="100"
                      placeholder=""
                      :class="{ 'p-invalid': formErrors.first_market_markup }"
                      class="form-input percentage-input"
                    />
                    <span class="percentage-suffix">%</span>
                  </div>
                  <small v-if="formErrors.first_market_markup" class="field-error">{{ formErrors.first_market_markup }}</small>
                  <small class="field-help">Primer porcentaje de markup en el marketplace</small>
                </div>
                
                <div class="form-field">
                  <label for="secondMarketMarkup">Segundo Markup de Marketplace (%)</label>
                  <div class="percentage-input-container">
                    <InputText
                      id="secondMarketMarkup"
                      v-model="formData.second_market_markup"
                      type="number"
                      step="0.01"
                      min="0"
                      max="100"
                      placeholder=""
                      :class="{ 'p-invalid': formErrors.second_market_markup }"
                      class="form-input percentage-input"
                    />
                    <span class="percentage-suffix">%</span>
                  </div>
                  <small v-if="formErrors.second_market_markup" class="field-error">{{ formErrors.second_market_markup }}</small>
                  <small class="field-help">Segundo porcentaje de markup en el marketplace</small>
                </div>
              </div>
              
              <div class="form-field">
                <label for="minimumDiscountThreshold">Mínimo de Descuentos Requerido ($)</label>
                <InputText
                  id="minimumDiscountThreshold"
                  v-model="formData.minimum_discount_threshold"
                  type="number"
                  step="0.01"
                  min="0"
                  placeholder=""
                  :class="{ 'p-invalid': formErrors.minimum_discount_threshold }"
                  class="form-input"
                />
                <small v-if="formErrors.minimum_discount_threshold" class="field-error">{{ formErrors.minimum_discount_threshold }}</small>
                <small class="field-help">Monto mínimo en descuentos que debe ofrecer un negocio para poder publicar sus productos</small>
              </div>
              
              <div class="form-field">
                <label for="planDuration">Duración del Plan (días)</label>
                <InputText
                  id="planDuration"
                  v-model="formData.plan_duration"
                  type="number"
                  min="1"
                  max="365"
                  placeholder=""
                  :class="{ 'p-invalid': formErrors.plan_duration }"
                  class="form-input"
                />
                <small v-if="formErrors.plan_duration" class="field-error">{{ formErrors.plan_duration }}</small>
                <small class="field-help">Número de días que dura un plan de este módulo (ej: 30, 60, 365)</small>
              </div>
              
              <div class="form-actions">
                <Button 
                  type="submit" 
                  :label="editingModule ? 'Actualizar' : 'Crear'"
                  :loading="isLoading"
                  icon="pi pi-save"
                  class="create-action-btn"
                />
                <Button 
                  v-if="editingModule"
                  type="button" 
                  label="Cancelar"
                  @click="cancelEdit"
                  icon="pi pi-times"
                  class="btn-secondary"
                />
              </div>
            </form>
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
import { ref, onMounted } from 'vue'
import { DataTable, Column, Button, InputText, ConfirmDialog } from 'primevue'
import { useToast } from 'primevue/usetoast'
import { useConfirm } from 'primevue/useconfirm'
import api from '@/js/services/api'

const toast = useToast()
const confirm = useConfirm()

// Reactive data
const modules = ref([])
const isLoading = ref(false)
const isTableLoading = ref(false)
const editingModule = ref(null)

// Form data
const formData = ref({
  name: '',
  client_price: null,
  agent_price: null,
  first_market_markup: null,
  second_market_markup: null,
  minimum_discount_threshold: null,
  plan_duration: null
})

const formErrors = ref({})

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

const submitForm = async () => {
  formErrors.value = {}
  
  // Basic validation
  if (!formData.value.name?.trim()) {
    formErrors.value.name = 'El nombre del módulo es requerido'
    return
  }
  
  
  if (formData.value.first_market_markup !== null && (formData.value.first_market_markup < 0 || formData.value.first_market_markup > 100)) {
    formErrors.value.first_market_markup = 'El primer markup debe estar entre 0 y 100'
    return
  }
  
  if (formData.value.second_market_markup !== null && (formData.value.second_market_markup < 0 || formData.value.second_market_markup > 100)) {
    formErrors.value.second_market_markup = 'El segundo markup debe estar entre 0 y 100'
    return
  }
  
  if (!formData.value.minimum_discount_threshold || formData.value.minimum_discount_threshold < 0) {
    formErrors.value.minimum_discount_threshold = 'El mínimo de descuentos debe ser mayor o igual a 0'
    return
  }
  
  if (formData.value.plan_duration !== null && (formData.value.plan_duration < 1 || formData.value.plan_duration > 365)) {
    formErrors.value.plan_duration = 'La duración del plan debe estar entre 1 y 365 días'
    return
  }

  isLoading.value = true
  try {
    if (editingModule.value) {
      // Update existing module
      await api.updateAlfaModule(editingModule.value.id, formData.value)
      toast.add({ 
        severity: 'success', 
        summary: 'Éxito', 
        detail: 'Módulo actualizado correctamente', 
        life: 3000 
      })
    } else {
      // Create new module
      await api.createAlfaModule(formData.value)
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
  formData.value = {
    name: module.name,
    client_price: module.client_price ? parseFloat(module.client_price) : null,
    agent_price: module.agent_price ? parseFloat(module.agent_price) : null,
    first_market_markup: module.first_market_markup ? parseFloat(module.first_market_markup) : null,
    second_market_markup: module.second_market_markup ? parseFloat(module.second_market_markup) : null,
    minimum_discount_threshold: parseFloat(module.minimum_discount_threshold) || null,
    plan_duration: module.plan_duration ? parseInt(module.plan_duration) : null
  }
}

const cancelEdit = () => {
  resetForm()
}

const resetForm = () => {
  editingModule.value = null
  formData.value = {
    name: '',
    client_price: null,
    agent_price: null,
    first_market_markup: null,
    second_market_markup: null,
    minimum_discount_threshold: null,
    plan_duration: null
  }
  formErrors.value = {}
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
</style>