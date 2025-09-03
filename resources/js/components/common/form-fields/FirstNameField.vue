<template>
  <FormField v-slot="firstNameField" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText
        v-bind="firstNameField"
        :disabled="disabled"
        autocomplete="given-name"
        class="w-100"
      />
      <label>{{ label }}</label>
    </FloatLabel>
    <Message v-if="firstNameField.errorMessage" severity="error">{{ firstNameField.errorMessage }}</Message>
  </FormField>
</template>

<script setup>
import { FloatLabel, InputText, Message } from 'primevue'
import { FormField } from '@primevue/forms'

const props = defineProps({
  name: { type: String, default: 'firstName' },
  label: { type: String, default: 'Nombre' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>