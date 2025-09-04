<template>
  <FormField v-slot="agencyNameField" name="agencyName" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText 
        v-bind="agencyNameField"
        inputId="agencyName_in_label"
        class="w-100"
        autocomplete="organization"
      />
      <label for="agencyName_in_label">Nombre de la Agencia</label>
    </FloatLabel>
    <Message 
      v-if="agencyNameField?.invalid" 
      class="mt-3" 
      severity="error" 
      size="small" 
      variant="simple"
    >
      {{ agencyNameField?.error?.message }}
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