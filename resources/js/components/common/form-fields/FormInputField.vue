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