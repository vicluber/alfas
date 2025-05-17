<template>
  <FormInputField
    :name="name"
    :label="label"
    :initialValue="initialValue"
    :className="className"
    :disabled="disabled"
  >
    <template #input="{ field, form }">
      <InputNumber
        v-bind="field"
        :inputId="name"
        class="w-100"
        :disabled="disabled"
        :placeholder="placeholder"
        :min="min"
        :max="max"
        :step="1"
        :useGrouping="false"
        mode="decimal"
        :minFractionDigits="0"
        :maxFractionDigits="0"
      />
    </template>
  </FormInputField>
</template>

<script setup>
import FormInputField from './FormInputField.vue';
import InputNumber from 'primevue/inputnumber';

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  initialValue: { type: Number, default: null },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  placeholder: { type: String, default: '' },
  min: Number,
  max: Number,
});
</script>