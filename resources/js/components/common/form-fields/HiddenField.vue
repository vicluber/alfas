<template>
  <FormField v-slot="$field" :name="name">
    <input
      v-bind="$field"
      type="hidden"
      :value="value"
    />
  </FormField>
</template>

<script setup>
import { FormField } from '@primevue/forms'

defineProps({
  name: {
    type: String,
    required: true
  },
  value: {
    type: [String, Number],
    default: ''
  }
})
</script>