<template>
  <FormInputField :name="name" :label="label" :initialValue="initialValue" :className="className">
    <template #input="{ field }">
      <DatePicker
        v-bind="$field"
        :showIcon="true"
        :minDate="minDate"
        :dateFormat="dateFormat"
        :iconDisplay="iconDisplay"
        :inputId="name"
        class="w-100"
      />
    </template>
  </FormInputField>
</template>

<script setup>
import { DatePicker } from 'primevue';
import FormInputField from './FormInputField.vue';

defineProps({
  name: {
    type: String,
    required: true
  }, 
  label: {
    type: String,
    required: true
  }, 
  initialValue: String, 
  className: String, 
  minDate: Date,
  dateFormat: {
    type: String,
    default: 'dd-mm-yy', 
  },
  iconDisplay: {
    type: String,
    default: 'input',
  },
});
</script>