<template>
  <FormField v-slot="$field" name="nameProduct" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputText
        v-bind="$field"
        inputId="nameProduct"
        class="w-100"
      />
      <label for="nameProduct">Nombre</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { InputText, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'

defineProps({
  className: { type: String, default: '' }
})
</script>