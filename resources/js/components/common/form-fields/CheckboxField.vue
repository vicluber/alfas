<template>
  <div class="modern-checkbox-field" :class="className">
    <FormField v-slot="$field" :name="name">
      <div class="checkbox-container">
        <div class="checkbox-wrapper">
          <Checkbox 
            v-bind="$field" 
            :binary="true" 
            :inputId="name" 
            class="modern-checkbox"
          />
          <label class="checkbox-label" :for="name">
            <slot>{{ label }}</slot>
          </label>
        </div>
        
        <div v-if="$field?.invalid" class="checkbox-error">
          <i class="pi pi-exclamation-circle error-icon"></i>
          <span class="error-message">{{ $field?.error?.message }}</span>
        </div>
      </div>
    </FormField>
  </div>
</template>

<script setup>
import { FormField } from '@primevue/forms';
import { Checkbox, Message } from 'primevue';

defineProps({
  name: { type: String, required: true },
  label: { type: String, default: '' },
  className: { type: String, default: '' },
});
</script>

<style scoped>
/* Modern Checkbox Field Container */
.modern-checkbox-field {
  margin-bottom: 1.5rem;
  position: relative;
}

.checkbox-container {
  position: relative;
}

.checkbox-wrapper {
  display: flex;
  align-items: flex-start;
  gap: 0.875rem;
  padding: 0.75rem 0;
}

/* Checkbox Label */
.checkbox-label {
  color: #374151;
  font-size: 1rem;
  font-weight: 500;
  line-height: 1.5;
  cursor: pointer;
  transition: color 0.3s ease;
  flex: 1;
  margin: 0;
  user-select: none;
}

.checkbox-label:hover {
  color: #2c3e50;
}

/* Modern Checkbox Styling */
:deep(.modern-checkbox) {
  margin-top: 0.125rem;
  margin-right: 0rem;
  flex-shrink: 0;
}

:deep(.modern-checkbox .p-checkbox-box) {
  width: 1.25rem;
  height: 1.25rem;
  border: 2px solid #d1d5db;
  border-radius: 6px;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
  position: relative;
}

:deep(.modern-checkbox:not(.p-checkbox-disabled):hover .p-checkbox-box) {
  border-color: #3291a1;
  box-shadow: 0 4px 8px rgba(50, 145, 161, 0.15);
  transform: translateY(-1px);
}

:deep(.modern-checkbox .p-checkbox-box.p-highlight) {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border-color: #3291a1;
  box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
}

:deep(.modern-checkbox .p-checkbox-box.p-highlight .p-checkbox-icon) {
  color: white;
  font-size: 0.875rem;
  font-weight: 700;
}

/* Checkbox Focus State */
:deep(.modern-checkbox .p-checkbox-box:focus) {
  outline: none;
  border-color: #3291a1;
  box-shadow: 0 0 0 3px rgba(50, 145, 161, 0.1), 0 4px 8px rgba(50, 145, 161, 0.15);
}

/* Disabled State */
:deep(.modern-checkbox.p-checkbox-disabled .p-checkbox-box) {
  background: #f9fafb;
  border-color: #e5e7eb;
  cursor: not-allowed;
  box-shadow: none;
}

:deep(.modern-checkbox.p-checkbox-disabled) + .checkbox-label {
  color: #9ca3af;
  cursor: not-allowed;
}

/* Error State */
.checkbox-error {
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

/* Error state for checkbox */
:deep(.checkbox-container:has(.checkbox-error) .p-checkbox-box) {
  border-color: #f87171;
  background: #fef2f2;
}

:deep(.checkbox-container:has(.checkbox-error) .p-checkbox-box.p-highlight) {
  background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
  border-color: #ef4444;
}

/* Checkbox link styling (for terms and conditions) */
.checkbox-label :deep(a) {
  color: #3291a1;
  text-decoration: none;
  font-weight: 600;
  transition: all 0.3s ease;
  border-bottom: 1px solid transparent;
}

.checkbox-label :deep(a:hover) {
  color: #2c7d8c;
  border-bottom-color: #2c7d8c;
  text-decoration: none;
}

.checkbox-label :deep(a:focus) {
  outline: 2px solid rgba(50, 145, 161, 0.3);
  outline-offset: 2px;
  border-radius: 2px;
}

/* Enhanced Interactive States */
.checkbox-wrapper:hover .checkbox-label {
  color: #2c3e50;
}

.checkbox-wrapper:has(:focus) .checkbox-label {
  color: #3291a1;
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
  .modern-checkbox-field {
    margin-bottom: 1.25rem;
  }
  
  .checkbox-wrapper {
    gap: 0.75rem;
    padding: 0.625rem 0;
  }
  
  .checkbox-label {
    font-size: 0.95rem;
  }
  
  :deep(.modern-checkbox .p-checkbox-box) {
    width: 1.125rem;
    height: 1.125rem;
  }
  
  .checkbox-error {
    padding: 0.625rem 0.875rem;
  }
  
  .error-message {
    font-size: 0.8rem;
  }
}

@media (max-width: 480px) {
  .checkbox-label {
    font-size: 0.9rem;
  }
  
  :deep(.modern-checkbox .p-checkbox-box) {
    width: 1rem;
    height: 1rem;
  }
  
  :deep(.modern-checkbox .p-checkbox-box.p-highlight .p-checkbox-icon) {
    font-size: 0.75rem;
  }
}
</style>
