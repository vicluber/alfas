<template>
  <FormField v-slot="decimalField" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputNumber
        v-bind="decimalField"
        :inputId="inputId || name"
        :min="0"
        mode="decimal"
        :useGrouping="false"
        class="w-100"
      />
      <label :for="inputId || name">{{ label }}</label>
    </FloatLabel>
    <Message v-if="decimalField.errorMessage" severity="error">{{ decimalField.errorMessage }}</Message>
  </FormField>
</template>

<script setup>
import { InputNumber, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'

defineProps({ 
  name: { type: String, required: true },
  label: { type: String, required: true },
  inputId: { type: String, default: '' },
  className: { type: String, default: '' }
})
</script>