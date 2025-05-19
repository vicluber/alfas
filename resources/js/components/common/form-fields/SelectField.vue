<template>
  <FormInputField
    :name="name"
    :label="label"
    :className="className"
    :disabled="disabled"
  >
    <template #input="{ field, form }">
      <Select 
        :name="name"
        :options="options"
        :optionLabel="optionLabel"
        :optionValue="optionValue"               
        fluid
      />
    </template>
  </FormInputField>
</template>

<script setup>
import FormInputField from './FormInputField.vue';
import { Select } from 'primevue';

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  options: { type: Array, required: true },
  optionLabel: { type: String, default: 'label' },
  optionValue: { type: String, default: 'value' },

  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  autocomplete: { type: String, default: 'off' },
  type: { type: String, default: 'text' },
});
</script>