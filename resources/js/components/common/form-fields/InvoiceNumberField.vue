<template>
  <TextField
    name="invoiceNumber"
    label="Número de factura"
    :className="className"
    type="text"
    autocomplete="off"
  />
</template>

<script setup>
import TextField from '@/js/components/common/form-fields/TextField.vue';

defineProps({
  className: { type: String, default: '' },
});
</script>