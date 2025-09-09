<template>
  <FormField v-slot="nameProductField" name="nameProduct" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText
        v-bind="nameProductField"
        inputId="nameProduct"
        class="w-100"
      />
      <label for="nameProduct">Nombre</label>
    </FloatLabel>
    <Message v-if="nameProductField.errorMessage" severity="error">{{ nameProductField.errorMessage }}</Message>
  </FormField>
</template>

<script setup>
import { InputText, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'

defineProps({
  className: { type: String, default: '' }
})
</script>