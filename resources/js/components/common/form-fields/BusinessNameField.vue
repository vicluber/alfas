<template>
  <FormField v-slot="businessNameField" name="businessName" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText 
        v-bind="businessNameField"
        inputId="businessName_in_label"
        class="w-100"
        autocomplete="organization"
      />
      <label for="businessName_in_label">Nombre del Negocio</label>
    </FloatLabel>
    <Message 
      v-if="businessNameField?.invalid" 
      class="mt-3" 
      severity="error" 
      size="small" 
      variant="simple"
    >
      {{ businessNameField?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { InputText, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';

defineProps({
  className: { type: String, default: 'col-12' }
});
</script>