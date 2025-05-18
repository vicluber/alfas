<template>
  <NumberField
    name="price"
    label="Precio"
    :initialValue="initialValue"
    :className="className"
    :disabled="disabled"
    mode="currency"
    currency="ARS"
    locale="es-AR"
    :useGrouping="true"
    :min="0"
    :minFractionDigits="2"
    :maxFractionDigits="2"
    autocomplete="off"
  />
</template>

<script setup>
import NumberField from './NumberField.vue';

const props = defineProps({
  initialValue: { type: Number, default: null },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>