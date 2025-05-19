<template>
  <FormField v-slot="$field" :name="name" :initialValue="initialValue" :class="['mb-3',className]">
    <FloatLabel variant="in">
      <slot name="input" :field="$field"></slot>
      <label :for="name">{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { FormField } from '@primevue/forms';
import { FloatLabel, Message } from 'primevue';

defineProps({
  name: String,
  label: String,
  initialValue: { type: [String, Number, Date], default: '' },
  className: String,
});
</script>