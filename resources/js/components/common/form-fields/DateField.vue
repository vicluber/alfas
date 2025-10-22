<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <DatePicker
        v-bind="$field"
        :showIcon="true"
        :minDate="minDate"
        :dateFormat="dateFormat"
        :iconDisplay="iconDisplay"
        :inputId="name + '_in_label'"
        :disabled="disabled"
        class="w-100"
      />
      <label :for="name + '_in_label'">{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { computed } from 'vue';
import { DatePicker, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  initialValue: { type: [String, Date], default: '' },
  className: { type: String, default: '' },
  minDate: { type: [Date, String], default: null },
  disabled: { type: Boolean, default: false },
  dateFormat: { type: String, default: 'dd-mm-yy' },
  iconDisplay: { type: String, default: 'input' },
});

// Convierte initialValue a Date si es string ISO
// const parsedInitialValue = computed(() => {
//   if (!props.initialValue) return null;
//   if (props.initialValue instanceof Date) return props.initialValue;
//   // Si es string ISO, conviértelo a Date
//   const date = new Date(props.initialValue);
//   return isNaN(date.getTime()) ? null : date;
// });
</script>