<template>
  <FormField v-slot="lastNameField" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText
        v-bind="lastNameField"
        :disabled="disabled"
        autocomplete="family-name"
        class="w-100"
      />
      <label>{{ label }}</label>
    </FloatLabel>
    <Message v-if="lastNameField.errorMessage" severity="error">{{ lastNameField.errorMessage }}</Message>
  </FormField>
</template>

<script setup>
import { FloatLabel, InputText, Message } from 'primevue'
import { FormField } from '@primevue/forms'

const props = defineProps({
  name: { type: String, default: 'lastName' },
  label: { type: String, default: 'Apellido' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>