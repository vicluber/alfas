<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-wrench"></i>
          </div>
          <h1 class="dashboard-title">Ejemplo: PrimeVue Default</h1>
          <p class="dashboard-subtitle">Usando componentes PrimeVue directos con validación manual</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Form Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-user-plus"></i>
            <h3>Formulario con PrimeVue Default</h3>
          </div>
          <div class="modern-card-body">
            <form @submit.prevent="submitForm" class="primevue-form">
              
              <div class="form-grid">
                <!-- First Name -->
                <div class="form-field">
                  <label for="firstName">
                    Nombre *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Ingresa tu nombre completo'"></i>
                  </label>
                  <InputText
                    id="firstName"
                    v-model="formData.firstName"
                    placeholder="Ingresa tu nombre"
                    :class="{ 'p-invalid': formErrors.firstName }"
                    class="form-input"
                  />
                  <small v-if="formErrors.firstName" class="field-error">{{ formErrors.firstName }}</small>
                </div>

                <!-- Last Name -->
                <div class="form-field">
                  <label for="lastName">
                    Apellido *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Ingresa tu apellido completo'"></i>
                  </label>
                  <InputText
                    id="lastName"
                    v-model="formData.lastName"
                    placeholder="Ingresa tu apellido"
                    :class="{ 'p-invalid': formErrors.lastName }"
                    class="form-input"
                  />
                  <small v-if="formErrors.lastName" class="field-error">{{ formErrors.lastName }}</small>
                </div>

                <!-- Email -->
                <div class="form-field">
                  <label for="email">
                    Email *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Tu dirección de correo electrónico'"></i>
                  </label>
                  <InputText
                    id="email"
                    v-model="formData.email"
                    type="email"
                    placeholder="correo@ejemplo.com"
                    :class="{ 'p-invalid': formErrors.email }"
                    class="form-input"
                  />
                  <small v-if="formErrors.email" class="field-error">{{ formErrors.email }}</small>
                </div>

                <!-- Phone -->
                <div class="form-field">
                  <label for="phone">
                    Teléfono *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Número de teléfono de contacto'"></i>
                  </label>
                  <InputText
                    id="phone"
                    v-model="formData.phone"
                    type="tel"
                    placeholder="+1234567890"
                    :class="{ 'p-invalid': formErrors.phone }"
                    class="form-input"
                  />
                  <small v-if="formErrors.phone" class="field-error">{{ formErrors.phone }}</small>
                </div>

                <!-- Price -->
                <div class="form-field">
                  <label for="price">
                    Precio *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Precio en dólares estadounidenses'"></i>
                  </label>
                  <div class="price-input-container">
                    <InputText
                      id="price"
                      v-model="formData.price"
                      type="number"
                      step="0.01"
                      min="0"
                      placeholder="0.00"
                      :class="{ 'p-invalid': formErrors.price }"
                      class="form-input price-input"
                    />
                    <span class="price-prefix">$</span>
                  </div>
                  <small v-if="formErrors.price" class="field-error">{{ formErrors.price }}</small>
                </div>

                <!-- Quantity -->
                <div class="form-field">
                  <label for="quantity">
                    Cantidad *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Número de unidades'"></i>
                  </label>
                  <InputText
                    id="quantity"
                    v-model="formData.quantity"
                    type="number"
                    min="1"
                    placeholder="1"
                    :class="{ 'p-invalid': formErrors.quantity }"
                    class="form-input"
                  />
                  <small v-if="formErrors.quantity" class="field-error">{{ formErrors.quantity }}</small>
                </div>

                <!-- Category -->
                <div class="form-field">
                  <label for="category">
                    Categoría *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Selecciona una categoría del producto'"></i>
                  </label>
                  <Dropdown
                    id="category"
                    v-model="formData.category"
                    :options="categoryOptions"
                    optionLabel="label"
                    optionValue="value"
                    placeholder="Seleccionar categoría"
                    :class="{ 'p-invalid': formErrors.category }"
                    class="form-input"
                  />
                  <small v-if="formErrors.category" class="field-error">{{ formErrors.category }}</small>
                </div>

                <!-- Birth Date -->
                <div class="form-field">
                  <label for="birthDate">
                    Fecha de Nacimiento *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Tu fecha de nacimiento'"></i>
                  </label>
                  <Calendar
                    id="birthDate"
                    v-model="formData.birthDate"
                    placeholder="Seleccionar fecha"
                    :class="{ 'p-invalid': formErrors.birthDate }"
                    class="form-input"
                    dateFormat="dd/mm/yy"
                    :maxDate="new Date()"
                  />
                  <small v-if="formErrors.birthDate" class="field-error">{{ formErrors.birthDate }}</small>
                </div>
              </div>

              <!-- Description -->
              <div class="form-field full-width">
                <label for="description">
                  Descripción *
                  <i class="pi pi-info-circle tooltip-icon" 
                     v-tooltip.top="'Descripción detallada del producto o servicio'"></i>
                </label>
                <Textarea
                  id="description"
                  v-model="formData.description"
                  placeholder="Escribe una descripción detallada..."
                  :class="{ 'p-invalid': formErrors.description }"
                  class="form-input"
                  rows="4"
                />
                <small v-if="formErrors.description" class="field-error">{{ formErrors.description }}</small>
                <small class="field-help">Mínimo 10 caracteres</small>
              </div>

              <!-- Terms Checkbox -->
              <div class="checkbox-section">
                <div class="checkbox-field">
                  <Checkbox
                    id="acceptTerms"
                    v-model="formData.acceptTerms"
                    :binary="true"
                    :class="{ 'p-invalid': formErrors.acceptTerms }"
                  />
                  <label for="acceptTerms" class="checkbox-label">
                    Acepto los términos y condiciones *
                    <i class="pi pi-info-circle tooltip-icon" 
                       v-tooltip.top="'Debes aceptar los términos para continuar'"></i>
                  </label>
                </div>
                <small v-if="formErrors.acceptTerms" class="field-error">{{ formErrors.acceptTerms }}</small>
              </div>

              <div class="form-actions">
                <Button 
                  type="submit" 
                  label="Enviar Formulario"
                  icon="pi pi-save"
                  class="create-action-btn"
                  :loading="isLoading"
                />
                <Button 
                  type="button" 
                  label="Limpiar"
                  icon="pi pi-refresh"
                  class="btn-secondary"
                  @click="resetForm"
                />
              </div>
            </form>
          </div>
        </div>

        <!-- Features Info -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-info-circle"></i>
            <h3>Características: PrimeVue Default</h3>
          </div>
          <div class="modern-card-body">
            <div class="features-grid">
              <div class="feature-item">
                <i class="pi pi-check-circle text-warning"></i>
                <div>
                  <h4>Labels Estáticos</h4>
                  <p>Labels fijos arriba de los inputs, sin animación</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-warning"></i>
                <div>
                  <h4>Validación Manual</h4>
                  <p>Requiere programar validaciones y manejo de errores manualmente</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-warning"></i>
                <div>
                  <h4>Más Espacio Vertical</h4>
                  <p>Labels arriba + inputs + ayuda = más altura total</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-warning"></i>
                <div>
                  <h4>Control Total</h4>
                  <p>Control completo sobre cada aspecto del formulario</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-warning"></i>
                <div>
                  <h4>Tooltips Personalizados</h4>
                  <p>Fácil agregar iconos de ayuda con tooltips explicativos</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-warning"></i>
                <div>
                  <h4>Grid Layout</h4>
                  <p>CSS Grid nativo para layouts complejos y responsivos</p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { Button, InputText, Dropdown, Calendar, Textarea, Checkbox } from 'primevue'
import { useToast } from 'primevue/usetoast'

const toast = useToast()

// Form state
const isLoading = ref(false)
const formData = ref({
  firstName: '',
  lastName: '',
  email: '',
  phone: '',
  price: null,
  quantity: 1,
  category: '',
  birthDate: null,
  description: '',
  acceptTerms: false
})

const formErrors = ref({})

// Form options
const categoryOptions = ref([
  { label: 'Turismo', value: 'turismo' },
  { label: 'Cosmética', value: 'cosmetica' },
  { label: 'Gastronomía', value: 'gastronomia' },
  { label: 'Tecnología', value: 'tecnologia' }
])

// Form validation
const validateForm = () => {
  formErrors.value = {}

  if (!formData.value.firstName?.trim()) {
    formErrors.value.firstName = 'El nombre es requerido'
  }

  if (!formData.value.lastName?.trim()) {
    formErrors.value.lastName = 'El apellido es requerido'
  }

  if (!formData.value.email?.trim()) {
    formErrors.value.email = 'El email es requerido'
  } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.value.email)) {
    formErrors.value.email = 'Email inválido'
  }

  if (!formData.value.phone?.trim()) {
    formErrors.value.phone = 'El teléfono es requerido'
  }

  if (!formData.value.price || formData.value.price <= 0) {
    formErrors.value.price = 'El precio debe ser mayor a 0'
  }

  if (!formData.value.quantity || formData.value.quantity < 1) {
    formErrors.value.quantity = 'La cantidad debe ser mínimo 1'
  }

  if (!formData.value.category) {
    formErrors.value.category = 'La categoría es requerida'
  }

  if (!formData.value.birthDate) {
    formErrors.value.birthDate = 'La fecha de nacimiento es requerida'
  }

  if (!formData.value.description?.trim()) {
    formErrors.value.description = 'La descripción es requerida'
  } else if (formData.value.description.trim().length < 10) {
    formErrors.value.description = 'La descripción debe tener al menos 10 caracteres'
  }

  if (!formData.value.acceptTerms) {
    formErrors.value.acceptTerms = 'Debe aceptar los términos y condiciones'
  }

  return Object.keys(formErrors.value).length === 0
}

// Form submission
const submitForm = async () => {
  if (!validateForm()) {
    return
  }

  isLoading.value = true
  try {
    // Simulate API call
    await new Promise(resolve => setTimeout(resolve, 1000))
    
    console.log('Form submitted with PrimeVue Default:', formData.value)
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Formulario enviado correctamente (PrimeVue Default)',
      life: 3000
    })
  } catch (error) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al enviar el formulario',
      life: 3000
    })
  } finally {
    isLoading.value = false
  }
}

// Reset form
const resetForm = () => {
  formData.value = {
    firstName: '',
    lastName: '',
    email: '',
    phone: '',
    price: null,
    quantity: 1,
    category: '',
    birthDate: null,
    description: '',
    acceptTerms: false
  }
  formErrors.value = {}
  
  toast.add({
    severity: 'info',
    summary: 'Formulario Limpiado',
    detail: 'Todos los campos han sido limpiados',
    life: 2000
  })
}
</script>

<style lang="scss" scoped>
.primevue-form {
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
    }

    &.full-width {
      grid-column: 1 / -1;
    }
  }

  .checkbox-section {
    margin: 1.5rem 0;
    padding: 1rem;
    background: rgba(50, 145, 161, 0.05);
    border-radius: 12px;
    border: 1px solid rgba(50, 145, 161, 0.1);

    .checkbox-field {
      display: flex;
      align-items: center;
      gap: 0.75rem;

      .checkbox-label {
        cursor: pointer;
        font-weight: 500;
        color: #2c3e50;
        margin: 0;

        .tooltip-icon {
          color: #3291a1;
          font-size: 0.875rem;
          margin-left: 0.5rem;
          cursor: help;
          vertical-align: middle;
        }
      }
    }
  }

  .price-input-container {
    position: relative;
    display: flex;
    align-items: center;
    
    .price-input {
      padding-left: 2rem;
    }
    
    .price-prefix {
      position: absolute;
      left: 1rem;
      color: #6c757d;
      font-weight: 600;
      pointer-events: none;
      user-select: none;
    }
  }

  .form-actions {
    display: flex;
    gap: 1rem;
    padding-top: 1.5rem;
    margin-top: 1.5rem;
    border-top: 1px solid #e9ecef;
  }
}

.features-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 1.5rem;

  .feature-item {
    display: flex;
    align-items: flex-start;
    gap: 1rem;
    padding: 1rem;
    background: rgba(255, 193, 7, 0.1);
    border-radius: 12px;
    border: 1px solid rgba(255, 193, 7, 0.2);

    i {
      font-size: 1.5rem;
      margin-top: 0.25rem;
    }

    h4 {
      margin: 0 0 0.5rem 0;
      color: #2c3e50;
      font-size: 1rem;
      font-weight: 600;
    }

    p {
      margin: 0;
      color: #6c757d;
      font-size: 0.875rem;
      line-height: 1.4;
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

.text-warning {
  color: #ffc107;
}

// Tooltip content styling
:deep(.p-tooltip .p-tooltip-text) {
  white-space: pre-line;
  max-width: 300px;
  line-height: 1.4;
  font-size: 0.875rem;
}
</style>