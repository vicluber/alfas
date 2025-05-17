<template>
  <FormInputField
    name="price"
    label="Precio"
    :initialValue="initialValue"
    :className="className"
    :disabled="disabled"
  >
    <template #input="{ field, form }">
      <InputNumber
        v-bind="field"
        inputId="price"
        :min="0"
        mode="currency"
        currency="ARS"
        :useGrouping="true"
        :minFractionDigits="2"
        :maxFractionDigits="2"
        class="w-100"
        :disabled="disabled"
        :placeholder="placeholder"
        @blur="form.setTouched('price', true)"
      />
    </template>
  </FormInputField>
</template>

<script setup>
import FormInputField from '@/js/components/common/form-fields/FormInputField.vue';
import { InputNumber } from 'primevue';

const props = defineProps({
  initialValue: { type: [Number, String], default: '' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  placeholder: { type: String, default: '' },
});
</script>