<template>
  <FormField v-slot="$field" :name="name" :class="['mb-3', className]">
    <div class="form-check">
      <Checkbox v-bind="$field" :binary="true" :inputId="name" />
      <label class="form-check-label ms-2" :for="name">
        <slot>{{ label }}</slot>
      </label>
    </div>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { FormField } from '@primevue/forms';
import { Checkbox, Message } from 'primevue';

defineProps({
  name: { type: String, required: true },
  label: { type: String, default: '' },
  className: { type: String, default: '' },
});
</script>
