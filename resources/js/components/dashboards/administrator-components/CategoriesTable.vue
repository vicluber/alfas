<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-tags"></i>
          </div>
          <h1 class="dashboard-title">Gestión de Categorías</h1>
          <p class="dashboard-subtitle">Administra las categorías de productos del sistema</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Create New Category Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-plus"></i>
            <h3>{{ editingCategory ? 'Editar Categoría' : 'Crear Nueva Categoría' }}</h3>
          </div>
          <div class="modern-card-body">
            <form @submit.prevent="submitForm" class="category-form">
              <div class="form-row">
                <div class="form-field">
                  <label for="categoryName">Nombre de la Categoría</label>
                  <InputText
                    id="categoryName"
                    v-model="formData.name"
                    placeholder="Ej: Restaurantes, Hospedaje, Entretenimiento"
                    :class="{ 'p-invalid': formErrors.name }"
                    class="form-input"
                  />
                  <small v-if="formErrors.name" class="field-error">{{ formErrors.name }}</small>
                </div>
                
                <div class="form-field">
                  <label for="categorySlug">Slug (opcional)</label>
                  <InputText
                    id="categorySlug"
                    v-model="formData.slug"
                    placeholder="Se genera automáticamente si se deja vacío"
                    :class="{ 'p-invalid': formErrors.slug }"
                    class="form-input"
                  />
                  <small v-if="formErrors.slug" class="field-error">{{ formErrors.slug }}</small>
                </div>
              </div>

              <div class="form-row">
                <div class="form-field">
                  <label for="categoryDescription">Descripción</label>
                  <Textarea
                    id="categoryDescription"
                    v-model="formData.description"
                    placeholder="Descripción de la categoría..."
                    :class="{ 'p-invalid': formErrors.description }"
                    class="form-input"
                    rows="2"
                  />
                  <small v-if="formErrors.description" class="field-error">{{ formErrors.description }}</small>
                </div>

                <div class="form-field">
                  <label for="categoryModule">Módulo Alfa</label>
                  <Dropdown
                    id="categoryModule"
                    v-model="formData.alfa_module_id"
                    :options="alfaModules"
                    optionLabel="name"
                    optionValue="id"
                    placeholder="Seleccionar módulo"
                    :class="{ 'p-invalid': formErrors.alfa_module_id }"
                    class="form-select"
                  />
                  <small v-if="formErrors.alfa_module_id" class="field-error">{{ formErrors.alfa_module_id }}</small>
                </div>
              </div>

              <div class="form-row">
                <div class="form-field">
                  <label for="categoryColor">Color</label>
                  <div class="color-input-container">
                    <InputText
                      id="categoryColor"
                      v-model="formData.color"
                      placeholder="#FF5733"
                      :class="{ 'p-invalid': formErrors.color }"
                      class="form-input color-input"
                    />
                    <div class="color-preview" :style="{ backgroundColor: formData.color || '#cccccc' }"></div>
                  </div>
                  <small v-if="formErrors.color" class="field-error">{{ formErrors.color }}</small>
                  <small class="field-help">Código hexadecimal para identificar visualmente la categoría</small>
                </div>

                <div class="form-field">
                  <label for="categoryIcon">Icono (PrimeIcons)</label>
                  <InputText
                    id="categoryIcon"
                    v-model="formData.icon"
                    placeholder="pi-utensils"
                    :class="{ 'p-invalid': formErrors.icon }"
                    class="form-input"
                  />
                  <small v-if="formErrors.icon" class="field-error">{{ formErrors.icon }}</small>
                  <small class="field-help">Nombre del icono de PrimeIcons (sin 'pi-' al inicio)</small>
                </div>
              </div>

              <div class="form-field">
                <div class="checkbox-field">
                  <Checkbox
                    id="categoryActive"
                    v-model="formData.is_active"
                    :binary="true"
                  />
                  <label for="categoryActive">Categoría activa</label>
                </div>
              </div>
              
              <div class="form-actions">
                <Button 
                  type="submit" 
                  :label="editingCategory ? 'Actualizar' : 'Crear'"
                  :loading="isLoading"
                  icon="pi pi-save"
                  class="create-action-btn"
                />
                <Button 
                  v-if="editingCategory"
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
            <h3>Lista de Categorías</h3>
          </div>
          <div class="modern-card-body">
            <DataTable 
              :value="categories" 
              paginator 
              :rows="10" 
              :rowsPerPageOptions="[10, 20]" 
              tableStyle="min-width: 50rem"
              :loading="isTableLoading"
            >
              <Column field="id" header="ID" style="width: 80px"></Column>
              
              <Column field="name" header="Nombre">
                <template #body="{ data }">
                  <div class="category-name-cell">
                    <div class="category-color" :style="{ backgroundColor: data.color }"></div>
                    <span class="category-name">{{ data.name }}</span>
                  </div>
                </template>
              </Column>
              
              <Column field="slug" header="Slug">
                <template #body="{ data }">
                  <span class="category-slug">{{ data.slug }}</span>
                </template>
              </Column>
              
              <Column field="description" header="Descripción">
                <template #body="{ data }">
                  <span class="category-description">{{ data.description || '-' }}</span>
                </template>
              </Column>
              
              <Column field="icon" header="Icono">
                <template #body="{ data }">
                  <div class="icon-cell" v-if="data.icon">
                    <i :class="`pi pi-${data.icon}`" :style="{ color: data.color }"></i>
                    <span class="icon-name">{{ data.icon }}</span>
                  </div>
                  <span v-else>-</span>
                </template>
              </Column>

              <Column field="is_active" header="Estado">
                <template #body="{ data }">
                  <Tag 
                    :value="data.is_active ? 'Activa' : 'Inactiva'" 
                    :severity="data.is_active ? 'success' : 'danger'"
                  />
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
                      @click="editCategory(data)"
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
import { DataTable, Column, Button, InputText, Textarea, Checkbox, ConfirmDialog, Tag } from 'primevue'
import Dropdown from 'primevue/dropdown'
import { useToast } from 'primevue/usetoast'
import { useConfirm } from 'primevue/useconfirm'
import api from '@/js/services/api'

const toast = useToast()
const confirm = useConfirm()

// Reactive data
const categories = ref([])
const alfaModules = ref([])
const isLoading = ref(false)
const isTableLoading = ref(false)
const editingCategory = ref(null)

// Form data
const formData = ref({
  name: '',
  slug: '',
  description: '',
  color: '#3291a1',
  icon: '',
  is_active: true,
  alfa_module_id: null
})

const formErrors = ref({})

// Methods
const loadCategories = async () => {
  isTableLoading.value = true
  try {
    const response = await api.getCategories()
    categories.value = response.data.data || response.data
  } catch (error) {
    console.error('Error loading categories:', error)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al cargar las categorías',
      life: 3000
    })
  } finally {
    isTableLoading.value = false
  }
}

const loadAlfaModules = async () => {
  try {
    const response = await api.getAlfaModules()
    alfaModules.value = response.data.data || response.data
  } catch (error) {
    console.error('Error loading alfa modules:', error)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al cargar los módulos alfa',
      life: 3000
    })
  }
}

const submitForm = async () => {
  formErrors.value = {}
  
  // Basic validation
  if (!formData.value.name?.trim()) {
    formErrors.value.name = 'El nombre de la categoría es requerido'
    return
  }

  if (!formData.value.alfa_module_id) {
    formErrors.value.alfa_module_id = 'El módulo alfa es requerido'
    return
  }
  
  // Color validation
  if (formData.value.color && !/^#[0-9A-Fa-f]{6}$/.test(formData.value.color)) {
    formErrors.value.color = 'El color debe ser un código hexadecimal válido (ej: #FF5733)'
    return
  }

  isLoading.value = true
  try {
    if (editingCategory.value) {
      // Update existing category
      await api.updateCategory(editingCategory.value.id, formData.value)
      toast.add({ 
        severity: 'success', 
        summary: 'Éxito', 
        detail: 'Categoría actualizada correctamente', 
        life: 3000 
      })
    } else {
      // Create new category
      await api.createCategory(formData.value)
      toast.add({ 
        severity: 'success', 
        summary: 'Éxito', 
        detail: 'Categoría creada correctamente', 
        life: 3000 
      })
    }
    
    // Reset form and reload data
    resetForm()
    await loadCategories()
  } catch (error) {
    console.error('Error submitting form:', error)
    
    // Handle validation errors from server
    if (error.response?.data?.errors) {
      formErrors.value = error.response.data.errors
    } else {
      toast.add({ 
        severity: 'error', 
        summary: 'Error', 
        detail: editingCategory.value ? 'Error al actualizar la categoría' : 'Error al crear la categoría', 
        life: 3000 
      })
    }
  } finally {
    isLoading.value = false
  }
}

const editCategory = (category) => {
  editingCategory.value = category
  formData.value = {
    name: category.name,
    slug: category.slug,
    description: category.description || '',
    color: category.color || '#3291a1',
    icon: category.icon || '',
    is_active: category.is_active !== false,
    alfa_module_id: category.alfa_module_id || null
  }
}

const cancelEdit = () => {
  resetForm()
}

const resetForm = () => {
  editingCategory.value = null
  formData.value = {
    name: '',
    slug: '',
    description: '',
    color: '#3291a1',
    icon: '',
    is_active: true,
    alfa_module_id: null
  }
  formErrors.value = {}
}

const confirmDelete = (category) => {
  confirm.require({
    message: `¿Estás seguro de que deseas eliminar la categoría "${category.name}"?`,
    header: 'Confirmar Eliminación',
    icon: 'pi pi-exclamation-triangle',
    rejectLabel: 'Cancelar',
    acceptLabel: 'Eliminar',
    rejectClass: 'p-button-secondary p-button-outlined',
    acceptClass: 'p-button-danger',
    accept: () => deleteCategory(category.id)
  })
}

const deleteCategory = async (categoryId) => {
  try {
    await api.deleteCategory(categoryId)
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Categoría eliminada correctamente', 
      life: 3000 
    })
    await loadCategories()
  } catch (error) {
    console.error('Error deleting category:', error)
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: 'Error al eliminar la categoría', 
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

// Lifecycle
onMounted(() => {
  loadCategories()
  loadAlfaModules()
})
</script>

<style lang="scss" scoped>
// Component-specific styles only
.category-form {
  .form-row {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1.5rem;
    
    @media (max-width: 768px) {
      grid-template-columns: 1fr;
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

.form-select {
  width: 100%;
}

.color-input-container {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  
  .color-input {
    flex: 1;
  }
  
  .color-preview {
    width: 40px;
    height: 40px;
    border-radius: 8px;
    border: 2px solid #e5e7eb;
    flex-shrink: 0;
  }
}

.checkbox-field {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  
  label {
    margin-bottom: 0 !important;
    cursor: pointer;
  }
}

.category-name-cell {
  display: flex;
  align-items: center;
  gap: 0.75rem;
}

.category-color {
  width: 20px;
  height: 20px;
  border-radius: 4px;
  border: 1px solid #e5e7eb;
  flex-shrink: 0;
}

.category-name {
  font-weight: 600;
  color: #2c3e50;
}

.category-slug {
  font-family: monospace;
  color: #6c757d;
  background: #f8f9fa;
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  font-size: 0.9rem;
}

.category-description {
  color: #6c757d;
  max-width: 200px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.icon-cell {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  
  i {
    font-size: 1.2rem;
  }
  
  .icon-name {
    font-family: monospace;
    font-size: 0.8rem;
    color: #6c757d;
  }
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
