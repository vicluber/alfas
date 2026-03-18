<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
    

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Create New Module Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-plus"></i>
            <h3>Crear Nuevo Módulo</h3>
          </div>
          <div class="modern-card-body">
            <BaseForm
              @submit="submitForm"
              class="module-form"
              :reset-on-submit="true"
              :validation-schema="validationSchema"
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
              
              <div class="form-field">
                <NumberField name="market_markup" label="Sobrecargo de Rincón de Descuentos (%)" className="form-field" />
                <small class="field-help">Porcentaje de sobrecargo aplicado a productos del rincón de descuentos</small>
              </div>
              
              <PriceField name="minimum_discount_threshold" label="Mínimo de Descuentos Requerido" className="form-field" />
              <small class="field-help">Monto mínimo en descuentos que debe ofrecer un negocio para poder publicar sus productos</small>
              
              <NumberField name="plan_duration" label="Duración del Plan (días)" className="form-field" />
              <small class="field-help">Número de días que dura un plan de este módulo (ej: 30, 60, 365)</small>

              <NumberField name="marketplace_listing_duration" label="Duración en Rincón de Descuentos (días)" className="form-field" />
              <small class="field-help">Número de días que un producto puede estar en el rincón de descuentos antes de expirar</small>

              <NumberField name="purchase_redemption_days" label="Días para canjear compra" className="form-field" />
              <small class="field-help">Número de días que tiene el cliente para canjear su compra en el negocio</small>

              <div class="form-actions">
                <button
                  type="submit"
                  :disabled="isLoading"
                  class="btn-primary create-action-btn"
                >
                  <i class="pi pi-save"></i>
                  <span>Crear</span>
                  <i v-if="isLoading" class="pi pi-spin pi-spinner ml-2"></i>
                </button>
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
              
              <Column field="market_markup" header="Sobrecargo">
                <template #body="{ data }">
                  <span class="markup-value">{{ data.market_markup ? formatPrice(data.market_markup) + '%' : '-' }}</span>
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

              <Column field="marketplace_listing_duration" header="Duración Rincón de Descuentos">
                <template #body="{ data }">
                  <span class="duration-value">{{ data.marketplace_listing_duration ? data.marketplace_listing_duration + ' días' : '-' }}</span>
                </template>
              </Column>

              <Column field="purchase_redemption_days" header="Días para Canjear">
                <template #body="{ data }">
                  <span class="duration-value">{{ data.purchase_redemption_days ? data.purchase_redemption_days + ' días' : '-' }}</span>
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

    <!-- Edit Module Dialog -->
    <Dialog v-model:visible="visibleEditDialog" header="Editar Módulo Alfa" :draggable="false" :modal="true" :style="{ width: '40rem' }">
      <EditAlfaModuleForm v-if="selectedModule" :module="selectedModule" @saved="onModuleSaved" />
    </Dialog>

    <!-- Delete Confirmation Dialog -->
    <ConfirmDialog />
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { DataTable, Column, Button, ConfirmDialog, Dialog } from 'primevue'
import { useToast } from 'primevue/usetoast'
import { useConfirm } from 'primevue/useconfirm'
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { TextField, NumberField, PriceField } from '@/js/components/common/form-fields'
import EditAlfaModuleForm from './EditAlfaModuleForm.vue'
import api from '@/js/services/api'

const toast = useToast()
const confirm = useConfirm()

// Local validation schema - ONLY fields in the create form
const validationSchema = yup.object({
  name: yup.string().required('El nombre del módulo es obligatorio'),
  client_price: yup.number().required('El precio del cliente es obligatorio').min(0, 'El precio debe ser mayor o igual a 0'),
  agent_price: yup.number().required('El precio del agente es obligatorio').min(0, 'El precio debe ser mayor o igual a 0'),
  market_markup: yup.number().required('El sobrecargo del rincón de descuentos es obligatorio').min(0, 'El sobrecargo debe ser mayor o igual a 0').max(100, 'El sobrecargo debe ser menor o igual a 100'),
  minimum_discount_threshold: yup.number().required('El mínimo de descuentos es obligatorio').min(0, 'El mínimo debe ser mayor o igual a 0'),
  plan_duration: yup.number().required('La duración del plan es obligatoria').min(1, 'La duración debe ser al menos 1 día'),
  marketplace_listing_duration: yup.number().required('La duración en rincón de descuentos es obligatoria').min(1, 'Debe ser al menos 1 día'),
  purchase_redemption_days: yup.number().required('Los días para canjear son obligatorios').min(1, 'Debe ser al menos 1 día')
})

// Reactive data
const modules = ref([])
const isLoading = ref(false)
const isTableLoading = ref(false)
const visibleEditDialog = ref(false)
const selectedModule = ref(null)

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

  isLoading.value = true
  try {
    await api.createAlfaModule(formValues)
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Módulo creado correctamente',
      life: 3000
    })

    // Reload data
    await loadModules()
  } catch (error) {
    console.error('Error submitting form:', error)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al crear el módulo',
      life: 3000
    })
  } finally {
    isLoading.value = false
  }
}

const editModule = (module) => {
  selectedModule.value = module
  visibleEditDialog.value = true
}

const onModuleSaved = async () => {
  visibleEditDialog.value = false
  await loadModules()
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