<template>
  <DecimalInputField
    name="priceDiscount"
    label="Descuento (%)"
    inputId="price-discount"
    v-bind="$props"
    @value-change="(val) => emit('value-change', val)"
  />
</template>

<script setup>
import DecimalInputField from './DecimalInputField.vue'

defineProps({
  initialValue: String,
  className: String
})

const emit = defineEmits(['value-change']);
</script>