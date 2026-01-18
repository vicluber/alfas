<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InputNumber
        v-bind="$field"
        :inputId="inputId || name"
        :min="0"
        mode="decimal"
        :useGrouping="false"
        class="w-100"
        @update:modelValue="onValueUpdate"
      />
      <label :for="inputId || name">{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { InputNumber, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  inputId: { type: String, default: '' },
  className: { type: String, default: '' }
})

const emit = defineEmits(['value-change']);

const onValueUpdate = (val) => {
  emit('value-change', val);
};
</script>