<template>
  <NumberField
    name="price"
    label="Precio"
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
    @value-change="(val) => emit('value-change', val)"
  />
</template>

<script setup>
import NumberField from './NumberField.vue';

const props = defineProps({
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});

const emit = defineEmits(['value-change']);
</script>