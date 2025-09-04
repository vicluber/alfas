<template>
  <FormField v-slot="taxNumberField" name="taxNumber" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText 
        v-bind="taxNumberField"
        inputId="taxNumber_in_label"
        class="w-100"
        autocomplete="off"
        :disabled="disabled"
      />
      <label for="taxNumber_in_label">CUIT</label>
    </FloatLabel>
    <Message 
      v-if="taxNumberField?.invalid" 
      class="mt-3" 
      severity="error" 
      size="small" 
      variant="simple"
    >
      {{ taxNumberField?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { InputText, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';

defineProps({
  className: { type: String, default: 'col-12' },
  disabled: { type: Boolean, default: false }
});
</script>