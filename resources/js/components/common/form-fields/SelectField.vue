<template>
  <FormField v-slot="selectField" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <Select
        v-bind="selectField"
        :inputId="name"
        :options="options"
        :optionLabel="optionLabel"
        :optionValue="optionValue"
        :disabled="disabled"
        fluid
      />
      <label :for="name">{{ label }}</label>
    </FloatLabel>
    <Message v-if="selectField.errorMessage" severity="error">{{ selectField.errorMessage }}</Message>
  </FormField>
</template>

<script setup>
import { Select, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  options: { type: Array, required: true },
  optionLabel: { type: String, default: 'label' },
  optionValue: { type: String, default: 'value' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>