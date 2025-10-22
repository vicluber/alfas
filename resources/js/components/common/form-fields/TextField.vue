<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText
        v-bind="$field"
        :inputId="name"
        class="w-100"
        :disabled="disabled"
        :autocomplete="autocomplete"
        :type="type"
      />
      <label :for="name">{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { InputText, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  autocomplete: { type: String, default: 'off' },
  type: { type: String, default: 'text' },
});
</script>