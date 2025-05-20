<template>
  <FormInputField
    :name="name"
    :label="label"
    :className="className"
  >
    <template #input="{ field }">
      <DatePicker
        v-bind="field"
        :showIcon="true"
        :minDate="minDate"
        :dateFormat="dateFormat"
        :iconDisplay="iconDisplay"
        :inputId="name"
        :disabled="disabled"
        class="w-100"
      />
    </template>
  </FormInputField>
</template>

<script setup>
import { computed } from 'vue';
import { DatePicker } from 'primevue';
import FormInputField from './FormInputField.vue';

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