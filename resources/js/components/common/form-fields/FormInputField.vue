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

/* Input Field Global Styling */
:deep(.p-inputtext) {
  width: 100%;
  padding: 1rem 1.25rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

:deep(.p-inputtext:focus) {
  outline: none;
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

:deep(.p-inputtext:hover:not(:focus)) {
  border-color: #9ca3af;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

/* Disabled State */
:deep(.p-inputtext:disabled) {
  background: #f9fafb;
  color: #6b7280;
  border-color: #e5e7eb;
  cursor: not-allowed;
  box-shadow: none;
}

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
  padding: 0.75rem 1rem;
  background: linear-gradient(135deg, #fef2f2 0%, #fee2e2 100%);
  border: 1px solid #fecaca;
  border-radius: 8px;
  animation: errorSlideIn 0.3s ease-out;
}

.error-icon {
  color: #ef4444;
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

/* Dropdown Field Specific Styling */
:deep(.p-dropdown) {
  width: 100%;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

:deep(.p-dropdown:not(.p-disabled):hover) {
  border-color: #9ca3af;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

:deep(.p-dropdown:not(.p-disabled).p-focus) {
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

:deep(.p-dropdown .p-dropdown-label) {
  padding: 1rem 1.25rem;
  font-size: 1rem;
}

/* Checkbox Field Specific Styling */
:deep(.p-checkbox) {
  width: 1.25rem;
  height: 1.25rem;
}

:deep(.p-checkbox .p-checkbox-box) {
  border: 2px solid #e5e7eb;
  border-radius: 6px;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
}

:deep(.p-checkbox:not(.p-checkbox-disabled):hover .p-checkbox-box) {
  border-color: #3291a1;
  box-shadow: 0 4px 8px rgba(50, 145, 161, 0.15);
}

:deep(.p-checkbox .p-checkbox-box.p-highlight) {
  background: #3291a1;
  border-color: #3291a1;
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
}

/* Textarea Specific Styling */
:deep(.p-textarea) {
  width: 100%;
  padding: 1rem 1.25rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
  resize: vertical;
  min-height: 120px;
}

:deep(.p-textarea:focus) {
  outline: none;
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

:deep(.p-textarea:hover:not(:focus)) {
  border-color: #9ca3af;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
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
  
  :deep(.p-inputtext),
  :deep(.p-dropdown .p-dropdown-label),
  :deep(.p-textarea) {
    padding: 0.875rem 1rem;
    font-size: 0.95rem;
  }
  
  .field-error {
    padding: 0.625rem 0.875rem;
  }
  
  .error-message {
    font-size: 0.8rem;
  }
}

@media (max-width: 480px) {
  :deep(.p-inputtext),
  :deep(.p-dropdown .p-dropdown-label),
  :deep(.p-textarea) {
    padding: 0.75rem 0.875rem;
    font-size: 0.9rem;
  }
}
</style>