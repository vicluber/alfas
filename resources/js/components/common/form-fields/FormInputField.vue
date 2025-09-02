<template>
  <div class="modern-form-field" :class="className">
    <FormField v-slot="$field" :name="name">
      <div class="field-container">
        <FloatLabel class="field-float-label">
          <slot name="input" :field="$field" :form="$field.form"></slot>
          <label :for="name" class="field-label">{{ label }}</label>
        </FloatLabel>
        
        <div v-if="$field?.invalid" class="field-error">
          <i class="pi pi-exclamation-circle error-icon"></i>
          <span class="error-message">{{ $field?.error?.message }}</span>
        </div>
      </div>
    </FormField>
  </div>
</template>

<script setup>
import { FormField } from '@primevue/forms';
import { FloatLabel, Message } from 'primevue';

defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  className: { type: String, default: '' },
});


</script>

<style scoped>
/* Modern Form Field Container */
.modern-form-field {
  margin-bottom: 1.5rem;
  position: relative;
}

.field-container {
  position: relative;
}

/* Float Label Styling */
.field-float-label {
  width: 100%;
  position: relative;
}

.field-label {
  font-weight: 600;
  color: #6b7280;
  font-size: 0.9rem;
  transition: all 0.3s ease;
  background: transparent;
  z-index: 2;
}

/* Component-specific input styling only */

/* Float Label States */
:deep(.p-float-label > label) {
  font-weight: 600;
  color: #6b7280;
  font-size: 0.9rem;
  transition: all 0.3s ease;
}

:deep(.p-float-label:focus-within > label),
:deep(.p-float-label.p-float-label-active > label) {
  color: #3291a1;
  font-size: 0.75rem;
  font-weight: 700;
  transform: translateY(-0.25rem);
}

/* Error State */
.field-error {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin-top: 0.75rem;
  animation: errorSlideIn 0.3s ease-out;
}

.error-icon {
  color: #dc2626;
  font-size: 0.9rem;
  flex-shrink: 0;
}

.error-message {
  color: #dc2626;
  font-size: 0.875rem;
  font-weight: 500;
  line-height: 1.4;
}

/* Error state for input */
:deep(.field-container:has(.field-error) .p-inputtext) {
  border-color: #f87171;
  background: #fef2f2;
}

:deep(.field-container:has(.field-error) .p-inputtext:focus) {
  border-color: #ef4444;
  box-shadow: 0 0 0 3px rgba(239, 68, 68, 0.1), 0 4px 12px rgba(239, 68, 68, 0.1);
}

/* Password Field Specific Styling */
:deep(.p-password) {
  width: 100%;
}

:deep(.p-password .p-inputtext) {
  width: 100%;
  padding-right: 3rem;
}

:deep(.p-password .p-password-toggle-mask) {
  right: 1rem;
  color: #6b7280;
  transition: color 0.3s ease;
}

:deep(.p-password .p-password-toggle-mask:hover) {
  color: #3291a1;
}

/* Dropdown component-specific styling removed - using global styles */

/* Checkbox component-specific styling removed - using global styles */

/* Textarea component-specific styling */
:deep(.p-textarea) {
  resize: vertical;
  min-height: 120px;
}

/* Animations */
@keyframes errorSlideIn {
  from {
    opacity: 0;
    transform: translateY(-10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Responsive Design */
@media (max-width: 768px) {
  .modern-form-field {
    margin-bottom: 1.25rem;
  }
  
  .field-error {
    padding: 0.625rem 0.875rem;
  }
  
  .error-message {
    font-size: 0.8rem;
  }
}
</style>