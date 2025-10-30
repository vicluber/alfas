<template>
  <div class="simple-checkbox-field" :class="className">
    <FormField v-slot="$field" :name="name">
      <div class="checkbox-container">
        <Checkbox 
          :modelValue="$field.value" 
          @update:modelValue="$field.onInput"
          @blur="$field.onBlur"
          :invalid="$field.invalid"
          :binary="true" 
          :inputId="name" 
        />
        <label :for="name">
          <slot>{{ label }}</slot>
        </label>
        
        <div v-if="$field?.invalid" class="error-message">
          {{ $field?.error?.message }}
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
.checkbox-container {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

label {
  cursor: pointer;
}

.error-message {
  color: red;
  font-size: 0.875rem;
  margin-top: 0.25rem;
}
</style>
