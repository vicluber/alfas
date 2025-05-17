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
        :min="min"
        :max="max"
        :placeholder="placeholder"
        :useGrouping="false"
        :step="1"
        mode="decimal"
        :minFractionDigits="0"
        :maxFractionDigits="0"
        @blur="form.setTouched(name, true)"
      />
    </template>
  </FormInputField>
</template>

<script setup>
import FormInputField from './FormInputField.vue';
import { InputNumber } from 'primevue';

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  initialValue: { type: [Number, String], default: '' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  min: { type: Number, default: undefined },
  max: { type: Number, default: undefined },
  placeholder: { type: String, default: '' },
});
</script>