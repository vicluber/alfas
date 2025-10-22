<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText
        v-bind="$field"
        :disabled="disabled"
        autocomplete="family-name"
        class="w-100"
      />
      <label>{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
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