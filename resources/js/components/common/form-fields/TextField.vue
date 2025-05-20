<template>
  <FormInputField
    :name="name"
    :label="label"
    :className="className"
    :disabled="disabled"
  >
    <template #input="{ field, form }">
      <InputText
        v-bind="field"
        :inputId="name"
        class="w-100"
        :disabled="disabled"
        :autocomplete="autocomplete"
        :type="type"
      />
    </template>
  </FormInputField>
</template>

<script setup>
import FormInputField from './FormInputField.vue';
import { InputText } from 'primevue';

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  autocomplete: { type: String, default: 'off' },
  type: { type: String, default: 'text' },
});
</script>