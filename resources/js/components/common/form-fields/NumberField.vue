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
        :useGrouping="useGrouping"
        :mode="mode"
        :currency="currency"
        :locale="locale"
        :minFractionDigits="minFractionDigits"
        :maxFractionDigits="maxFractionDigits"
        :autocomplete="autocomplete"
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
  min: { type: Number, default: 0 },
  max: { type: Number, default: null },
  mode: { type: String, default: 'decimal' },
  currency: { type: String, default: 'ARS' },
  locale: { type: String, default: 'es-AR' },
  useGrouping: { type: Boolean, default: false },
  autocomplete: { type: String, default: 'off' },
  minFractionDigits: { type: Number, default: 0 },
  maxFractionDigits: { type: Number, default: 0 },
});
</script>