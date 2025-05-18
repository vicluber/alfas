<template>
  <NumberField
    name="price"
    label="Precio"
    :initialValue="initialValue"
    :className="className"
    :disabled="disabled"
    :placeholder="placeholder"
    mode="currency"
    currency="ARS"
    :useGrouping="true"
    :minFractionDigits="2"
    :maxFractionDigits="2"
    :min="0"
  />
</template>

<script setup>
import NumberField from './NumberField.vue';

const props = defineProps({
  initialValue: { type: Number, default: null },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  placeholder: { type: String, default: '' },
});
</script>