<template>
  <FormField v-slot="descriptionField" name="description" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText
        v-bind="descriptionField"
        inputId="description"
        class="w-100"
      />
      <label for="description">Descripción</label>
    </FloatLabel>
    <Message v-if="descriptionField.errorMessage" severity="error">{{ descriptionField.errorMessage }}</Message>
  </FormField>
</template>

<script setup>
import { InputText, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'

defineProps({
  className: { type: String, default: '' }
})
</script>