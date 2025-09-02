<template>
  <FormField v-slot="emailField" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText 
        v-bind="emailField"
        :inputId="name + '_in_label'"
        class="w-100"
        type="email"
        autocomplete="email"
        :disabled="disabled"
      />
      <label :for="name + '_in_label'">{{ label }}</label>
    </FloatLabel>
    <Message 
      v-if="emailField?.invalid" 
      class="mt-3" 
      severity="error" 
      size="small" 
      variant="simple"
    >
      {{ emailField?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { InputText, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';

const props = defineProps({
  name: { type: String, default: 'email' },
  label: { type: String, default: 'Email' },
  className: { type: String, default: 'col-12' },
  disabled: { type: Boolean, default: false },
});
</script>