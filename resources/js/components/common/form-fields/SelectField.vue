<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <Select
        v-bind="$field"
        :inputId="name"
        :options="options"
        :optionLabel="optionLabel"
        :optionValue="optionValue"
        :disabled="disabled"
        fluid
      />
      <label :for="name">{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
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