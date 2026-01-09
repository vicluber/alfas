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
            <Form v-slot="$form" :resolver="resolver" @submit="onFormSubmit" ref="formRef" class="rule-form">
              <!-- Main Fields Grid -->
              <div class="form-grid">
                <!-- Invoice Type -->
                <div class="form-field-with-tooltip">
                  <div class="form-field-content">
                    <SelectField
                      name="invoice_type"
                      label="Tipo de Factura"
                      :options="invoiceTypeOptions"
                    />
                    <small class="field-info">
                      ℹ️ <strong>Compra Producto Local</strong> no requiere reglas - el 100% va automáticamente al negocio vía OAuth.
                    </small>
                  </div>
                  <div class="tooltip-container">
                    <i class="pi pi-info-circle tooltip-icon"
                       v-tooltip.top="'Determina el tipo de transacción:\n• Compra de Plan Directa: Usuario compra plan directo\n• Venta de Agencia: Agencia vende plan a cliente\n• Venta en Marketplace: Usuario compra descuento revendido\n\n⚠️ Compra Producto Local NO aparece aquí porque:\n• El pago va DIRECTO del cliente al negocio (OAuth)\n• El negocio recibe el 100% automáticamente\n• No hay distribución de ingresos entre partes'"></i>
                  </div>
                </div>

                <!-- Alfa Module -->
                <div class="form-field-with-tooltip">
                  <div class="form-field-content">
                    <SelectField
                      name="alfa_module_id"
                      label="Módulo Alfa"
                      :options="moduleOptionsFormatted"
                      :required="true"
                    />
                  </div>
                  <div class="tooltip-container">
                    <i class="pi pi-info-circle tooltip-icon"
                       v-tooltip.top="'Especifica para qué módulo de negocio aplica esta regla:\n• Turismo: Para planes y productos turísticos\n• Cosmética: Para productos de belleza\n• Etc.\n\nDebes seleccionar un módulo específico.'"></i>
                  </div>
                </div>

                <!-- Receiver Role -->
                <div class="form-field-with-tooltip">
                  <div class="form-field-content">
                    <SelectField 
                      name="receiver_role"
                      label="Receptor"
                      :options="receiverRoleOptions"
                    />
                  </div>
                  <div class="tooltip-container">
                    <i class="pi pi-info-circle tooltip-icon"
                       v-tooltip.top="'Quién recibe este porcentaje de ingresos:\n• Alfas: La plataforma (siempre Persona ID 1)\n• Negocios: Dueños de negocios que ofrecen servicios\n• Agente: Representantes de agencias que hacen ventas\n• Revendedor: Dueño original del descuento en marketplace\n• Locatario: Socios de alojamiento (uso futuro)\n\nNOTA: Para roles geográficos, el sistema divide el porcentaje entre TODOS los interesados encontrados en la ubicación'"></i>
                  </div>
                </div>

                <!-- Amount Source -->
                <div class="form-field-with-tooltip">
                  <div class="form-field-content">
                    <SelectField 
                      name="amount_source"
                      label="Fuente del Monto"
                      :options="amountSourceOptions"
                    />
                  </div>
                  <div class="tooltip-container">
                    <i class="pi pi-info-circle tooltip-icon"
                       v-tooltip.top="'Especifica a qué cantidad de la factura se aplica el porcentaje:\n\n• Total Pagado: Monto total que pagó el cliente\n• Precio Esperado del Negocio: Lo que el negocio espera recibir\n• Sobrecargo de Alfas: Sobrecargo de la plataforma\n\n💡 EJEMPLO MARKETPLACE:\n• 100% de Precio Esperado del Negocio → Negocios\n• 70% de Sobrecargo de Alfas → Alfas\n• 30% de Sobrecargo de Alfas → Agentes'"></i>
                  </div>
                </div>

                <!-- Percentage -->
                <div class="form-field-with-tooltip">
                  <div class="form-field-content">
                    <PercentageField 
                      name="percentage"
                      label="Porcentaje"
                    />
                  </div>
                  <div class="tooltip-container">
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Qué porcentaje de la fuente del monto recibe este stakeholder.\n\n⚠️ REGLA CRÍTICA: Todas las reglas para la misma combinación de Tipo de Factura + Módulo + Fuente del Monto deben sumar EXACTAMENTE 100%\n\nEjemplo: Para Marketplace + Platform Markup:\n• 70% Platform + 30% Agent = 100%\n\nSi hay múltiples stakeholders geográficos, este porcentaje se divide entre todos ellos'"></i>
                  </div>
                </div>

                <!-- Geographic Toggle Button -->
                <div class="geographic-toggle-wrapper">
                  <Button 
                    type="button"
                    :label="showGeographic ? 'Ocultar Distribución Geográfica' : 'Mostrar Distribución Geográfica'"
                    :icon="showGeographic ? 'pi pi-eye-slash' : 'pi pi-map-marker'"
                    @click="showGeographic = !showGeographic"
                    class="geographic-toggle-btn"
                    :severity="showGeographic ? 'info' : 'secondary'"
                  />
                  <small class="geographic-hint">
                    {{ showGeographic ? '' : 'Configurar distribución por ubicación (opcional)' }}
                  </small>
                </div>
              </div>

              <!-- Geographic Fields Row (Conditional) -->
              <transition name="slide-down">
                <div v-show="showGeographic" class="geographic-fields">
                  <h4 class="geographic-title">
                    <i class="pi pi-map-marker"></i>
                    Distribución Geográfica
                  </h4>
                  <div class="geographic-grid">
                    <!-- Location Context -->
                    <div class="form-field-with-tooltip">
                      <div class="form-field-content">
                        <SelectField 
                          name="location_context"
                          label="Contexto de Ubicación"
                          :options="locationContextOptions"
                          :required="false"
                        />
                      </div>
                      <div class="tooltip-container">
                        <i class="pi pi-info-circle tooltip-icon"
                           v-tooltip.top="'De dónde obtener la ubicación geográfica para encontrar interesados:\n\n• Ubicación del Cliente: Ciudad donde vive el cliente/comprador\n• Ubicación del Plan: Ciudad destino del plan (donde se usará)\n• Ubicación del Producto: Ciudad donde está el negocio del producto\n\nEjemplo: Para encontrar agencias locales usa Ubicación del Cliente.\nPara encontrar negocios destino usa Ubicación del Plan.'"></i>
                      </div>
                    </div>

                    <!-- Geographic Scope -->
                    <div class="form-field-with-tooltip">
                      <div class="form-field-content">
                        <SelectField 
                          name="geographic_scope"
                          label="Alcance Geográfico"
                          :options="geographicScopeOptions"
                          :required="false"
                        />
                      </div>
                      <div class="tooltip-container">
                        <i class="pi pi-info-circle tooltip-icon"
                           v-tooltip.top="'Qué tan específica debe ser la coincidencia geográfica:\n\n• Barrio: Buscar interesados en el mismo barrio exacto\n• Ciudad: Buscar interesados en la misma ciudad exacta\n• Provincia: Buscar interesados en la misma provincia\n• País: Buscar interesados en el mismo país\n\n🔄 FALLBACK AUTOMÁTICO: Si no se encuentran interesados, el sistema prueba automáticamente los siguientes niveles (ej: Barrio → Ciudad → Provincia)'"></i>
                      </div>
                    </div>
                  </div>
                </div>
              </transition>

              
              <div class="form-actions">
                <Button 
                  type="submit" 
                  :label="editingRule ? 'Actualizar' : 'Crear'"
                  :loading="$form?.submitting"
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
            </Form>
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
import { ref, onMounted, computed, watch, nextTick } from 'vue'
import { DataTable, Column, Button, Tag, ConfirmDialog } from 'primevue'
import { Form } from '@primevue/forms'
import { useToast } from 'primevue/usetoast'
import { useConfirm } from 'primevue/useconfirm'
import * as yup from 'yup'
import api from '@/js/services/api'
import { SelectField, PercentageField } from '@/js/components/common/form-fields'

const toast = useToast()
const confirm = useConfirm()

// Reactive data
const rules = ref([])
const options = ref({})
const isTableLoading = ref(false)
const editingRule = ref(null)
const formRef = ref(null)
const showGeographic = ref(false)

// Yup validation schema - must be a function that returns a schema
const resolver = () => yup.object({
  invoice_type: yup.string().required('El tipo de factura es requerido'),
  alfa_module_id: yup.number().required('El módulo alfa es requerido'),
  receiver_role: yup.string().required('El receptor es requerido'),
  amount_source: yup.string().required('La fuente del monto es requerida'),
  percentage: yup.number().min(0.01, 'El porcentaje debe ser mayor a 0').max(100, 'El porcentaje no puede ser mayor a 100').required('El porcentaje es requerido'),
  location_context: yup.string().nullable(),
  geographic_scope: yup.string().nullable()
})

// Computed options for SelectField components
const invoiceTypeOptions = computed(() =>
  (options.value.invoice_types || []).map(item => ({
    label: item.label,
    value: item.value
  }))
)

const moduleOptionsFormatted = computed(() =>
  (options.value.alfa_modules || []).map(module => ({
    label: module.name,
    value: module.id
  }))
)

const receiverRoleOptions = computed(() => 
  (options.value.receiver_roles || []).map(item => ({
    label: item.label,
    value: item.value
  }))
)

const amountSourceOptions = computed(() =>
  (options.value.amount_sources || [])
    .filter(item => !['subtotal', 'tax_amount', 'business_discount_amount', 'original_price'].includes(item.value))
    .map(item => ({
      label: item.label,
      value: item.value
    }))
)

const locationContextOptions = computed(() => 
  (options.value.location_contexts || []).map(item => ({
    label: item.label,
    value: item.value
  }))
)

const geographicScopeOptions = computed(() => 
  (options.value.geographic_scopes || []).map(item => ({
    label: item.label,
    value: item.value
  }))
)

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

const onFormSubmit = async (form) => {
  if (!form.valid) {
    return
  }

  // Extract form values
  const formValues = {}
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value
  }

  // Include geographic fields (can be null if not filled)
  const submitData = {
    invoice_type: formValues.invoice_type,
    alfa_module_id: formValues.alfa_module_id,
    receiver_role: formValues.receiver_role,
    amount_source: formValues.amount_source,
    percentage: formValues.percentage,
    location_context: formValues.location_context || null,
    geographic_scope: formValues.geographic_scope || null
  }

  try {
    if (editingRule.value) {
      // Update existing rule
      await api.updateRevenueDistributionRule(editingRule.value.id, submitData)
      toast.add({ 
        severity: 'success', 
        summary: 'Éxito', 
        detail: 'Regla actualizada correctamente', 
        life: 3000 
      })
    } else {
      // Create new rule
      await api.createRevenueDistributionRule(submitData)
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
    
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: error.response?.data?.message || (editingRule.value ? 'Error al actualizar la regla' : 'Error al crear la regla'), 
      life: 3000 
    })
  }
}

const editRule = (rule) => {
  editingRule.value = rule
  
  // Show geographic section if rule has geographic data
  showGeographic.value = !!(rule.location_context || rule.geographic_scope)
  
  // Set form values through the form ref
  if (formRef.value) {
    formRef.value.setValues({
      invoice_type: rule.invoice_type,
      alfa_module_id: rule.alfa_module_id,
      receiver_role: rule.receiver_role,
      amount_source: rule.amount_source,
      percentage: rule.percentage,
      location_context: rule.location_context,
      geographic_scope: rule.geographic_scope
    })
  }
}

const cancelEdit = () => {
  resetForm()
}

const resetForm = () => {
  editingRule.value = null
  showGeographic.value = false
  if (formRef.value) {
    formRef.value.reset()
  }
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
    'platform': 'Alfas',
    'business': 'Negocios',
    'agent': 'Agente',
    'reseller': 'Revendedor',
    'host': 'Locatario (Hotel/Hostel/Airbnb)'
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
    'client_location': 'Ubicación del Cliente',
    'plan_location': 'Ubicación del Plan',
    'product_location': 'Ubicación del Producto'
  }
  return contextMap[context] || context
}

const getGeographicScopeLabel = (scope) => {
  const scopeMap = {
    'neighborhood': 'Barrio',
    'city': 'Ciudad',
    'state': 'Provincia',
    'country': 'País'
  }
  return scopeMap[scope] || scope
}

const getAmountSourceLabel = (source) => {
  const sourceMap = {
    'total_paid': 'Total Pagado',
    'business_expected_price': 'Precio Esperado del Negocio',
    'platform_markup_amount': 'Sobrecargo de Alfas',
    'subtotal': 'Subtotal',
    'tax_amount': 'Impuestos',
    'business_discount_amount': 'Descuento del Negocio',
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

  .form-field-with-tooltip {
    display: flex;
    align-items: flex-end;
    gap: 0.75rem;
    margin-bottom: 1.5rem;
  }

  .form-field-content {
    flex: 1;
    min-width: 0; // Allows flex item to shrink below content size
  }

  .tooltip-container {
    flex-shrink: 0;
    padding-bottom: 1.25rem; // Aligns with the center of the input field
    
    .tooltip-icon {
      color: #3291a1;
      font-size: 1rem;
      cursor: help;
      opacity: 0.7;
      transition: all 0.2s ease;
      padding: 0.5rem;
      border-radius: 50%;
      background: rgba(50, 145, 161, 0.1);
      display: flex;
      align-items: center;
      justify-content: center;
      width: 2rem;
      height: 2rem;
      
      &:hover {
        opacity: 1;
        color: #2c7d8c;
        background: rgba(50, 145, 161, 0.2);
        transform: scale(1.1);
      }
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
      align-items: flex-start;
      justify-content: space-between;
      gap: 1rem;
      
      .toggle-description {
        flex: 1;
        margin-left: 0.5rem;
        
        .toggle-subtitle {
          display: block;
          font-size: 0.85rem;
          color: #6c757d;
          font-weight: 400;
          margin-bottom: 0.25rem;
        }
      }
      
      .tooltip-icon {
        color: #3291a1;
        opacity: 0.7;
        transition: opacity 0.2s ease;
        flex-shrink: 0;
        
        &:hover {
          opacity: 1;
        }
      }
    }
  }

  .geographic-toggle-wrapper {
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
    align-items: center;
    padding: 1rem;
    
    .geographic-toggle-btn {
      width: 100%;
      font-size: 0.9rem;
    }
    
    .geographic-hint {
      color: #6c757d;
      font-size: 0.75rem;
      text-align: center;
      line-height: 1.2;
    }
  }

  .geographic-fields {
    padding: 1.5rem;
    background: rgba(50, 145, 161, 0.05);
    border-radius: 12px;
    border-left: 4px solid #3291a1;
    margin-top: 1.5rem;
    margin-bottom: 1rem;
    
    .geographic-title {
      display: flex;
      align-items: center;
      gap: 0.5rem;
      margin: 0 0 1.5rem 0;
      color: #3291a1;
      font-size: 1.1rem;
      font-weight: 600;
      
      i {
        font-size: 1rem;
      }
    }
    
    .geographic-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
      gap: 1.5rem;
    }
    
    .form-field {
      margin-bottom: 1rem;
      
      &:last-child {
        margin-bottom: 0;
      }
    }
  }

  .slide-down-enter-active,
  .slide-down-leave-active {
    transition: all 0.4s ease;
    overflow: hidden;
  }

  .slide-down-enter-from,
  .slide-down-leave-to {
    opacity: 0;
    transform: translateY(-20px);
    max-height: 0;
  }

  .slide-down-enter-to,
  .slide-down-leave-from {
    opacity: 1;
    transform: translateY(0);
    max-height: 500px;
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


  .form-actions {
    display: flex;
    gap: 1rem;
    padding-top: 1rem;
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

.field-info {
  color: #3291a1;
  font-size: 0.75rem;
  margin-top: 0.5rem;
  display: block;
  line-height: 1.3;
  padding: 0.5rem;
  background: rgba(50, 145, 161, 0.08);
  border-radius: 6px;
  border-left: 3px solid #3291a1;

  strong {
    font-weight: 600;
    color: #2c7d8c;
  }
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