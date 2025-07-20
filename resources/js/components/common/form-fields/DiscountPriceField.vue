<template>
  <DecimalInputField name="priceDiscount" label="Descuento (%)" inputId="price-discount" v-bind="$props" />
</template>

<script setup>
import DecimalInputField from './DecimalInputField.vue'

defineProps({ 
  initialValue: String, 
  className: String 
})

</script>