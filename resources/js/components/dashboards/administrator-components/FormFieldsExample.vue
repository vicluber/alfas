<template>
  <div class="dashboard-container">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-code"></i>
          </div>
          <h1 class="dashboard-title">Ejemplo: Custom FormFields</h1>
          <p class="dashboard-subtitle">Usando nuestros componentes FormField personalizados con FloatLabel</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        
        <!-- Form Section -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-user-plus"></i>
            <h3>Formulario con Custom FormFields</h3>
          </div>
          <div class="modern-card-body">
            <Form v-slot="$form" :resolver="resolver" @submit="onSubmit" class="custom-form">
              
              <div class="form-row">
                <TextField 
                  name="firstName" 
                  label="Nombre" 
                  className="col-md-6"
                />
                <TextField 
                  name="lastName" 
                  label="Apellido" 
                  className="col-md-6"
                />
              </div>

              <div class="form-row">
                <EmailField className="col-md-6" />
                <TextField 
                  name="phone" 
                  label="Teléfono" 
                  type="tel"
                  className="col-md-6"
                />
              </div>

              <div class="form-row">
                <PriceField className="col-md-6" />
                <NumberField 
                  name="quantity" 
                  label="Cantidad" 
                  className="col-md-6"
                />
              </div>

              <div class="form-row">
                <SelectField 
                  name="category" 
                  label="Categoría"
                  :options="categoryOptions"
                  className="col-md-6"
                />
                <DateField 
                  name="birthDate" 
                  label="Fecha de Nacimiento"
                  className="col-md-6"
                />
              </div>

              <DescriptionField className="col-12" />

              <CheckboxField 
                name="acceptTerms" 
                label="Acepto los términos y condiciones"
                className="col-12"
              />

              <div class="form-actions">
                <Button 
                  type="submit" 
                  label="Enviar Formulario"
                  icon="pi pi-save"
                  class="create-action-btn"
                  :loading="$form?.submitting"
                />
                <Button 
                  type="button" 
                  label="Limpiar"
                  icon="pi pi-refresh"
                  class="btn-secondary"
                  @click="resetForm"
                />
              </div>
            </Form>
          </div>
        </div>

        <!-- Features Info -->
        <div class="modern-card">
          <div class="modern-card-header">
            <i class="pi pi-info-circle"></i>
            <h3>Características: Custom FormFields</h3>
          </div>
          <div class="modern-card-body">
            <div class="features-grid">
              <div class="feature-item">
                <i class="pi pi-check-circle text-success"></i>
                <div>
                  <h4>FloatLabel Animation</h4>
                  <p>Labels que se animan desde el interior del input hacia arriba</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-success"></i>
                <div>
                  <h4>Validación Automática</h4>
                  <p>Validación integrada con resolvers de Yup</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-success"></i>
                <div>
                  <h4>Diseño Compacto</h4>
                  <p>Menos espacio vertical, diseño más moderno</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-success"></i>
                <div>
                  <h4>Componentes Reutilizables</h4>
                  <p>FormFields específicos para cada tipo de dato</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-success"></i>
                <div>
                  <h4>Error Handling</h4>
                  <p>Mensajes de error automáticos con Message component</p>
                </div>
              </div>
              <div class="feature-item">
                <i class="pi pi-check-circle text-success"></i>
                <div>
                  <h4>Bootstrap Grid</h4>
                  <p>Compatible con clases de Bootstrap para layout</p>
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
import { Button } from 'primevue'
import { Form } from '@primevue/forms'
import { useToast } from 'primevue/usetoast'
import * as yup from 'yup'
import { 
  TextField, 
  EmailField, 
  PriceField, 
  NumberField, 
  SelectField, 
  DateField, 
  DescriptionField,
  CheckboxField 
} from '@/js/components/common/form-fields'

const toast = useToast()

// Validation schema
const resolver = yup.object({
  firstName: yup.string().required('El nombre es requerido'),
  lastName: yup.string().required('El apellido es requerido'),
  email: yup.string().email('Email inválido').required('El email es requerido'),
  phone: yup.string().required('El teléfono es requerido'),
  price: yup.number().positive('El precio debe ser positivo').required('El precio es requerido'),
  quantity: yup.number().integer('Debe ser un número entero').min(1, 'Mínimo 1').required('La cantidad es requerida'),
  category: yup.string().required('La categoría es requerida'),
  birthDate: yup.date().required('La fecha de nacimiento es requerida'),
  description: yup.string().min(10, 'Mínimo 10 caracteres').required('La descripción es requerida'),
  acceptTerms: yup.boolean().oneOf([true], 'Debe aceptar los términos')
})

// Form options
const categoryOptions = ref([
  { label: 'Turismo', value: 'turismo' },
  { label: 'Cosmética', value: 'cosmetica' },
  { label: 'Gastronomía', value: 'gastronomia' },
  { label: 'Tecnología', value: 'tecnologia' }
])

// Form submission
const onSubmit = (data) => {
  console.log('Form submitted with Custom FormFields:', data)
  toast.add({
    severity: 'success',
    summary: 'Éxito',
    detail: 'Formulario enviado correctamente (Custom FormFields)',
    life: 3000
  })
}

// Reset form
const resetForm = () => {
  // The Form component will handle this automatically
  toast.add({
    severity: 'info',
    summary: 'Formulario Limpiado',
    detail: 'Todos los campos han sido limpiados',
    life: 2000
  })
}
</script>

<style lang="scss" scoped>
.custom-form {
  .form-row {
    display: flex;
    flex-wrap: wrap;
    margin: 0 -0.5rem;
    
    > :deep(.col-md-6) {
      flex: 0 0 50%;
      max-width: 50%;
      padding: 0 0.5rem;
    }
    
    > :deep(.col-12) {
      flex: 0 0 100%;
      max-width: 100%;
      padding: 0 0.5rem;
    }
    
    @media (max-width: 768px) {
      > :deep(.col-md-6) {
        flex: 0 0 100%;
        max-width: 100%;
      }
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
    background: rgba(50, 145, 161, 0.05);
    border-radius: 12px;
    border: 1px solid rgba(50, 145, 161, 0.1);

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

.text-success {
  color: #28a745;
}
</style>