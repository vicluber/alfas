<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-percentage"></i>
          </div>
          <h1 class="dashboard-title">Reglas de Distribución de Ingresos</h1>
          <p class="dashboard-subtitle">Administra cómo se distribuyen los ingresos entre diferentes partes del sistema</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Create/Edit Form Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-plus"></i>
            <h3>{{ editingRule ? 'Editar Regla' : 'Crear Nueva Regla' }}</h3>
          </div>
          <div class="modern-card-body">
            <form @submit.prevent="submitForm" class="rule-form">
              <div class="form-grid">
                <!-- Invoice Type -->
                <div class="form-field">
                  <label for="invoiceType">
                    Tipo de Factura *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Determina el tipo de transacción:\n• Plan Purchase: Usuario compra plan directo\n• Product Purchase: Usuario compra producto con descuento\n• Agency Sale: Agencia vende plan a cliente\n• Marketplace Sale: Usuario compra descuento revendido'"></i>
                  </label>
                  <Dropdown
                    id="invoiceType"
                    v-model="formData.invoice_type"
                    :options="options.invoice_types"
                    optionLabel="label"
                    optionValue="value"
                    placeholder="Seleccionar tipo"
                    :class="{ 'p-invalid': formErrors.invoice_type }"
                    class="form-input"
                  />
                  <small v-if="formErrors.invoice_type" class="field-error">{{ formErrors.invoice_type }}</small>
                </div>

                <!-- Alfa Module -->
                <div class="form-field">
                  <label for="alfaModule">
                    Módulo Alfa
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Especifica para qué módulo de negocio aplica esta regla:\n• Turismo: Para planes y productos turísticos\n• Cosmética: Para productos de belleza\n• Vacío (Global): Se usa cuando no hay reglas específicas del módulo\n\nREGLA: Las reglas específicas del módulo SIEMPRE tienen prioridad sobre las globales'"></i>
                  </label>
                  <Dropdown
                    id="alfaModule"
                    v-model="formData.alfa_module_id"
                    :options="moduleOptions"
                    optionLabel="name"
                    optionValue="id"
                    placeholder="Seleccionar módulo (opcional)"
                    :class="{ 'p-invalid': formErrors.alfa_module_id }"
                    class="form-input"
                    showClear
                  />
                  <small v-if="formErrors.alfa_module_id" class="field-error">{{ formErrors.alfa_module_id }}</small>
                  <small class="field-help">Deja vacío para reglas globales de respaldo</small>
                </div>

                <!-- Receiver Role -->
                <div class="form-field">
                  <label for="receiverRole">
                    Receptor *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Quién recibe este porcentaje de ingresos:\n• Platform: Alfas (siempre Persona ID 1)\n• Business: Dueños de negocios que ofrecen servicios\n• Agent: Representantes de agencias que hacen ventas\n• Reseller: Dueño original del descuento en marketplace\n• Host: Socios de alojamiento (uso futuro)\n\nNOTA: Para roles geográficos, el sistema divide el porcentaje entre TODOS los stakeholders encontrados en la ubicación'"></i>
                  </label>
                  <Dropdown
                    id="receiverRole"
                    v-model="formData.receiver_role"
                    :options="options.receiver_roles"
                    optionLabel="label"
                    optionValue="value"
                    placeholder="Seleccionar receptor"
                    :class="{ 'p-invalid': formErrors.receiver_role }"
                    class="form-input"
                  />
                  <small v-if="formErrors.receiver_role" class="field-error">{{ formErrors.receiver_role }}</small>
                </div>

                <!-- Amount Source -->
                <div class="form-field">
                  <label for="amountSource">
                    Fuente del Monto *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Especifica a qué cantidad de la factura se aplica el porcentaje:\n\n• Total Paid: Monto total que pagó el cliente\n• Business Expected: Lo que el negocio espera recibir\n• Platform Markup: Sobrecargo de la plataforma\n• Subtotal: Monto antes de impuestos\n• Tax Amount: Monto de impuestos\n• Business Discount: Descuento dado por el negocio\n• Original Price: Precio original antes de descuentos\n\n💡 EJEMPLO MARKETPLACE:\n• 100% de Business Expected → Business\n• 70% de Platform Markup → Platform\n• 30% de Platform Markup → Agentes'"></i>
                  </label>
                  <Dropdown
                    id="amountSource"
                    v-model="formData.amount_source"
                    :options="options.amount_sources"
                    optionLabel="label"
                    optionValue="value"
                    placeholder="Seleccionar fuente del monto"
                    :class="{ 'p-invalid': formErrors.amount_source }"
                    class="form-input"
                  />
                  <small v-if="formErrors.amount_source" class="field-error">{{ formErrors.amount_source }}</small>
                </div>

                <!-- Percentage -->
                <div class="form-field">
                  <label for="percentage">
                    Porcentaje *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Qué porcentaje de la fuente del monto recibe este stakeholder.\n\n⚠️ REGLA CRÍTICA: Todas las reglas para la misma combinación de Tipo de Factura + Módulo + Fuente del Monto deben sumar EXACTAMENTE 100%\n\nEjemplo: Para Marketplace + Platform Markup:\n• 70% Platform + 30% Agent = 100%\n\nSi hay múltiples stakeholders geográficos, este porcentaje se divide entre todos ellos'"></i>
                  </label>
                  <div class="percentage-input-container">
                    <InputText
                      id="percentage"
                      v-model="formData.percentage"
                      type="number"
                      step="0.01"
                      min="0"
                      max="100"
                      placeholder="0.00"
                      :class="{ 'p-invalid': formErrors.percentage }"
                      class="form-input percentage-input"
                    />
                    <span class="percentage-suffix">%</span>
                  </div>
                  <small v-if="formErrors.percentage" class="field-error">{{ formErrors.percentage }}</small>
                </div>

                <!-- Geographic Distribution Toggle -->
                <div class="geographic-toggle">
                  <div class="toggle-header">
                    <div class="checkbox-field">
                      <Checkbox
                        id="enableGeographic"
                        v-model="enableGeographicMatching"
                        :binary="true"
                      />
                      <label for="enableGeographic" class="toggle-label">
                        <span class="toggle-title">Distribución Geográfica</span>
                        <span class="toggle-subtitle">Filtrar receptores por ubicación geográfica</span>
                        <span class="toggle-subtitle">Ejemplo: Si se "vendío un producto local" en el módulo "hogar" y se quiere mandar el "20%" repartido entre todos los "negosios" que hayan en el barrio donde se vendió el producto. Contexto sería "product location" y alcance sería "barrio"</span>
                      </label>
                    </div>
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Controla si esta regla utiliza filtros geográficos.\n\n✅ Habilitado: Los receptores se filtran por ubicación (ciudad, estado, etc.)\n❌ Deshabilitado: La regla se aplica globalmente\n\n💡 GUÍA RÁPIDA:\n• Platform: Siempre deshabilitado (global)\n• Agent/Business: Normalmente habilitado (por ubicación)'"></i>
                  </div>
                </div>

                <!-- Geographic Fields (conditionally shown) -->
                <div v-if="enableGeographicMatching" class="geographic-fields">
                  <!-- Location Context -->
                  <div class="form-field">
                    <label for="locationContext">
                      Contexto de Ubicación
                      <i class="pi pi-info-circle tooltip-icon" 
                         v-tooltip.top="'De dónde obtener la ubicación geográfica para encontrar stakeholders:\n\n• Client Location: Ciudad donde vive el cliente/comprador\n• Plan Location: Ciudad destino del plan (donde se usará)\n• Product Location: Ciudad donde está el negocio del producto\n\nEjemplo: Para encontrar agencias locales usa Client Location.\nPara encontrar negocios destino usa Plan Location.'"></i>
                    </label>
                    <Dropdown
                      id="locationContext"
                      v-model="formData.location_context"
                      :options="options.location_contexts"
                      optionLabel="label"
                      optionValue="value"
                      placeholder="Seleccionar contexto"
                      :class="{ 'p-invalid': formErrors.location_context }"
                      class="form-input"
                      showClear
                    />
                    <small v-if="formErrors.location_context" class="field-error">{{ formErrors.location_context }}</small>
                  </div>

                  <!-- Geographic Scope -->
                  <div class="form-field">
                    <label for="geographicScope">
                      Alcance Geográfico
                      <i class="pi pi-info-circle tooltip-icon" 
                         v-tooltip.top="'Qué tan específica debe ser la coincidencia geográfica:\n\n• Neighborhood: Buscar stakeholders en el mismo barrio exacto\n• City: Buscar stakeholders en la misma ciudad exacta\n• State: Buscar stakeholders en el mismo estado/provincia\n• Country: Buscar stakeholders en el mismo país\n\n🔄 FALLBACK AUTOMÁTICO: Si no se encuentran stakeholders, el sistema prueba automáticamente los siguientes niveles (ej: Neighborhood → City → State)'"></i>
                    </label>
                    <Dropdown
                      id="geographicScope"
                      v-model="formData.geographic_scope"
                      :options="options.geographic_scopes"
                      optionLabel="label"
                      optionValue="value"
                      placeholder="Seleccionar alcance"
                      :class="{ 'p-invalid': formErrors.geographic_scope }"
                      class="form-input"
                      showClear
                    />
                    <small v-if="formErrors.geographic_scope" class="field-error">{{ formErrors.geographic_scope }}</small>
                  </div>
                </div>
              </div>

              
              <div class="form-actions">
                <Button 
                  type="submit" 
                  :label="editingRule ? 'Actualizar' : 'Crear'"
                  :loading="isLoading"
                  icon="pi pi-save"
                  class="create-action-btn"
                />
                <Button 
                  v-if="editingRule"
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
            <h3>Lista de Reglas de Distribución</h3>
          </div>
          <div class="modern-card-body">
            <DataTable 
              :value="rules" 
              paginator 
              :rows="15" 
              :rowsPerPageOptions="[15, 30]" 
              tableStyle="min-width: 50rem"
              :loading="isTableLoading"
              sortField="invoice_type"
              :sortOrder="1"
            >
              <Column field="invoice_type" header="Tipo Factura" sortable>
                <template #body="{ data }">
                  <Tag :value="getInvoiceTypeLabel(data.invoice_type)" :severity="getInvoiceTypeSeverity(data.invoice_type)" />
                </template>
              </Column>
              
              <Column field="alfa_module" header="Módulo" sortable>
                <template #body="{ data }">
                  <span v-if="data.alfa_module">{{ data.alfa_module.name }}</span>
                  <Tag v-else value="Global" severity="info" />
                </template>
              </Column>

              <Column field="receiver_role" header="Receptor" sortable>
                <template #body="{ data }">
                  <Tag :value="getReceiverRoleLabel(data.receiver_role)" :severity="getReceiverRoleSeverity(data.receiver_role)" />
                </template>
              </Column>

              <Column field="amount_source" header="Fuente Monto" sortable>
                <template #body="{ data }">
                  <Tag :value="getAmountSourceLabel(data.amount_source)" :severity="getAmountSourceSeverity(data.amount_source)" />
                </template>
              </Column>

              <Column field="percentage" header="Porcentaje" sortable>
                <template #body="{ data }">
                  <span class="percentage-value">{{ data.percentage }}%</span>
                </template>
              </Column>

              <Column field="location_context" header="Contexto Ubicación">
                <template #body="{ data }">
                  <span v-if="data.location_context">{{ getLocationContextLabel(data.location_context) }}</span>
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column field="geographic_scope" header="Alcance">
                <template #body="{ data }">
                  <span v-if="data.geographic_scope">{{ getGeographicScopeLabel(data.geographic_scope) }}</span>
                  <span v-else class="text-muted">-</span>
                </template>
              </Column>

              <Column header="Flags" style="width: 120px">
                <template #body="{ data }">
                  <div class="flags-column">
                    <Tag v-if="data.location_context && data.geographic_scope" value="Geo" severity="success" class="small-tag" />
                  </div>
                </template>
              </Column>

              <Column header="Acciones" style="width: 200px">
                <template #body="{ data }">
                  <div class="table-actions">
                    <Button 
                      icon="pi pi-pencil" 
                      @click="editRule(data)"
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
import { ref, onMounted, computed, watch } from 'vue'
import { DataTable, Column, Button, InputText, Dropdown, Checkbox, Tag, ConfirmDialog } from 'primevue'
import { useToast } from 'primevue/usetoast'
import { useConfirm } from 'primevue/useconfirm'
import api from '@/js/services/api'

const toast = useToast()
const confirm = useConfirm()

// Reactive data
const rules = ref([])
const options = ref({})
const isLoading = ref(false)
const isTableLoading = ref(false)
const editingRule = ref(null)

// UX checkbox for geographic fields visibility
const enableGeographicMatching = ref(false)

// Watch geographic checkbox to clear fields when disabled
watch(enableGeographicMatching, (enabled) => {
  if (!enabled) {
    formData.value.location_context = null
    formData.value.geographic_scope = null
  }
})

// Form data
const formData = ref({
  invoice_type: '',
  alfa_module_id: null,
  receiver_role: '',
  amount_source: 'total_paid',
  location_context: null,
  geographic_scope: null,
  percentage: 0,
})

const formErrors = ref({})

// Computed
const moduleOptions = computed(() => {
  return [
    { id: null, name: 'Global (Sin módulo específico)' },
    ...(options.value.alfa_modules || [])
  ]
})

// Methods
const loadRules = async () => {
  isTableLoading.value = true
  try {
    const response = await api.getRevenueDistributionRules()
    rules.value = response.data.data || response.data
  } catch (error) {
    console.error('Error loading rules:', error)
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: 'Error al cargar las reglas', 
      life: 3000 
    })
  } finally {
    isTableLoading.value = false
  }
}

const loadOptions = async () => {
  try {
    const response = await api.getRevenueDistributionRuleOptions()
    options.value = response.data.data
  } catch (error) {
    console.error('Error loading options:', error)
  }
}

const submitForm = async () => {
  formErrors.value = {}
  
  // Basic validation
  if (!formData.value.invoice_type) {
    formErrors.value.invoice_type = 'El tipo de factura es requerido'
  }
  if (!formData.value.receiver_role) {
    formErrors.value.receiver_role = 'El receptor es requerido'
  }
  if (!formData.value.amount_source) {
    formErrors.value.amount_source = 'La fuente del monto es requerida'
  }
  if (!formData.value.percentage || formData.value.percentage <= 0) {
    formErrors.value.percentage = 'El porcentaje debe ser mayor a 0'
  }

  if (Object.keys(formErrors.value).length > 0) {
    return
  }

  isLoading.value = true
  try {
    if (editingRule.value) {
      // Update existing rule
      await api.updateRevenueDistributionRule(editingRule.value.id, formData.value)
      toast.add({ 
        severity: 'success', 
        summary: 'Éxito', 
        detail: 'Regla actualizada correctamente', 
        life: 3000 
      })
    } else {
      // Create new rule
      await api.createRevenueDistributionRule(formData.value)
      toast.add({ 
        severity: 'success', 
        summary: 'Éxito', 
        detail: 'Regla creada correctamente', 
        life: 3000 
      })
    }
    
    // Reset form and reload data
    resetForm()
    await loadRules()
  } catch (error) {
    console.error('Error submitting form:', error)
    
    // Handle validation errors from server
    if (error.response?.data?.errors) {
      formErrors.value = error.response.data.errors
    } else {
      toast.add({ 
        severity: 'error', 
        summary: 'Error', 
        detail: error.response?.data?.message || (editingRule.value ? 'Error al actualizar la regla' : 'Error al crear la regla'), 
        life: 3000 
      })
    }
  } finally {
    isLoading.value = false
  }
}

const editRule = (rule) => {
  editingRule.value = rule
  
  // Set UX checkbox based on whether rule has geographic data
  enableGeographicMatching.value = !!(rule.location_context && rule.geographic_scope)
  
  formData.value = {
    invoice_type: rule.invoice_type,
    alfa_module_id: rule.alfa_module_id,
    receiver_role: rule.receiver_role,
    amount_source: rule.amount_source,
    location_context: rule.location_context,
    geographic_scope: rule.geographic_scope,
    percentage: rule.percentage,
  }
}

const cancelEdit = () => {
  resetForm()
}

const resetForm = () => {
  editingRule.value = null
  enableGeographicMatching.value = false
  formData.value = {
    invoice_type: '',
    alfa_module_id: null,
    receiver_role: '',
    amount_source: 'total_paid',
    location_context: null,
    geographic_scope: null,
    percentage: 0,
  }
  formErrors.value = {}
}

const confirmDelete = (rule) => {
  confirm.require({
    message: `¿Estás seguro de que deseas eliminar esta regla de distribución?`,
    header: 'Confirmar Eliminación',
    icon: 'pi pi-exclamation-triangle',
    rejectLabel: 'Cancelar',
    acceptLabel: 'Eliminar',
    rejectClass: 'p-button-secondary p-button-outlined',
    acceptClass: 'p-button-danger',
    accept: () => deleteRule(rule.id)
  })
}

const deleteRule = async (ruleId) => {
  try {
    await api.deleteRevenueDistributionRule(ruleId)
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Regla eliminada correctamente', 
      life: 3000 
    })
    await loadRules()
  } catch (error) {
    console.error('Error deleting rule:', error)
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: 'Error al eliminar la regla', 
      life: 3000 
    })
  }
}

// Label helpers
const getInvoiceTypeLabel = (type) => {
  const typeMap = {
    'direct_plan_purchase': 'Compra Plan Directa',
    'local_product_purchase': 'Compra Producto Local',
    'agency_plan_sale': 'Venta Plan Agente',
    'marketplace_product_purchase': 'Compra Producto Marketplace',
    'host_plan_invitation': 'Invitación Plan Host'
  }
  return typeMap[type] || type
}

const getInvoiceTypeSeverity = (type) => {
  const severityMap = {
    'direct_plan_purchase': 'success',
    'local_product_purchase': 'info',
    'agency_plan_sale': 'warning',
    'marketplace_product_purchase': 'help',
    'host_plan_invitation': 'contrast'
  }
  return severityMap[type] || 'secondary'
}

const getReceiverRoleLabel = (role) => {
  const roleMap = {
    'platform': 'Platform',
    'business': 'Business',
    'agent': 'Agent',
    'reseller': 'Reseller',
    'host': 'Host'
  }
  return roleMap[role] || role
}

const getReceiverRoleSeverity = (role) => {
  const severityMap = {
    'platform': 'contrast',
    'business': 'success',
    'agent': 'info',
    'reseller': 'warning',
    'host': 'help'
  }
  return severityMap[role] || 'secondary'
}

const getLocationContextLabel = (context) => {
  const contextMap = {
    'client_location': 'Client Location',
    'plan_location': 'Plan Location',
    'product_location': 'Product Location'
  }
  return contextMap[context] || context
}

const getGeographicScopeLabel = (scope) => {
  const scopeMap = {
    'neighborhood': 'Neighborhood',
    'city': 'City',
    'state': 'State',
    'country': 'Country'
  }
  return scopeMap[scope] || scope
}

const getAmountSourceLabel = (source) => {
  const sourceMap = {
    'total_paid': 'Total Pagado',
    'business_expected_price': 'Esperado Negocio',
    'platform_markup_amount': 'Markup Plataforma',
    'subtotal': 'Subtotal',
    'tax_amount': 'Impuestos',
    'business_discount_amount': 'Descuento Negocio',
    'original_price': 'Precio Original'
  }
  return sourceMap[source] || source
}

const getAmountSourceSeverity = (source) => {
  const severityMap = {
    'total_paid': 'info',
    'business_expected_price': 'success',
    'platform_markup_amount': 'warning',
    'subtotal': 'help',
    'tax_amount': 'contrast',
    'business_discount_amount': 'secondary',
    'original_price': 'danger'
  }
  return severityMap[source] || 'secondary'
}

// Lifecycle
onMounted(async () => {
  await Promise.all([loadRules(), loadOptions()])
})
</script>

<style lang="scss" scoped>
.rule-form {
  .form-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
    gap: 1.5rem;
    margin-bottom: 1.5rem;
  }

  .form-field {
    label {
      display: block;
      margin-bottom: 0.5rem;
      font-weight: 600;
      color: #2c3e50;
    }
  }

  .geographic-toggle {
    margin: 1.5rem 0;
    padding: 1rem;
    background: rgba(50, 145, 161, 0.08);
    border-radius: 12px;
    border: 1px solid rgba(50, 145, 161, 0.2);
    transition: all 0.3s ease;
    
    &:hover {
      background: rgba(50, 145, 161, 0.12);
      border-color: rgba(50, 145, 161, 0.3);
    }
    
    .toggle-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      
      .checkbox-field {
        display: flex;
        align-items: center;
        gap: 0.75rem;
        
        .toggle-label {
          cursor: pointer;
          
          .toggle-title {
            display: block;
            font-weight: 600;
            color: #2c3e50;
            font-size: 0.95rem;
            margin-bottom: 0.25rem;
          }
          
          .toggle-subtitle {
            display: block;
            font-size: 0.85rem;
            color: #6c757d;
            font-weight: 400;
          }
        }
      }
      
      .tooltip-icon {
        color: #3291a1;
        opacity: 0.7;
        transition: opacity 0.2s ease;
        
        &:hover {
          opacity: 1;
        }
      }
    }
  }

  .geographic-fields {
    padding: 1.25rem;
    background: rgba(50, 145, 161, 0.05);
    border-radius: 12px;
    border-left: 4px solid #3291a1;
    margin-bottom: 1rem;
    animation: slideDown 0.3s ease-out;
    
    .form-field {
      margin-bottom: 1rem;
      
      &:last-child {
        margin-bottom: 0;
      }
    }
  }

  @keyframes slideDown {
    from {
      opacity: 0;
      transform: translateY(-10px);
    }
    to {
      opacity: 1;
      transform: translateY(0);
    }
  }

  .checkbox-group {
    display: flex;
    gap: 2rem;
    margin-bottom: 1.5rem;
    
    .checkbox-field {
      display: flex;
      align-items: center;
      gap: 0.5rem;
      
      .checkbox-label {
        font-weight: 500;
        color: #2c3e50;
        cursor: pointer;
      }
    }
  }

  .form-actions {
    display: flex;
    gap: 1rem;
    padding-top: 1rem;
  }

  .percentage-input-container {
    position: relative;
    display: flex;
    align-items: center;
    
    .percentage-input {
      padding-right: 2rem;
    }
    
    .percentage-suffix {
      position: absolute;
      right: 1rem;
      color: #6c757d;
      font-weight: 600;
      pointer-events: none;
      user-select: none;
    }
  }
}

.percentage-value {
  font-weight: 600;
  color: #3291a1;
}

.flags-column {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  
  .small-tag {
    font-size: 0.75rem;
    padding: 0.125rem 0.375rem;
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
  color: #6b7280;
  font-size: 0.875rem;
  margin-top: 0.25rem;
  display: block;
}

.text-muted {
  color: #6b7280;
  font-style: italic;
}

.tooltip-icon {
  color: #3291a1;
  font-size: 0.875rem;
  margin-left: 0.5rem;
  cursor: help;
  vertical-align: middle;
  
  &:hover {
    color: #2c7d8c;
  }
}

// Tooltip content styling
:deep(.p-tooltip .p-tooltip-text) {
  white-space: pre-line;
  max-width: 400px;
  line-height: 1.4;
  font-size: 0.875rem;
  
  // Style bullet points
  line-height: 1.5;
}
</style>