<template>
  <NumberField
    name="invoiceNumber"
    label="Numero de factura"
    :initialValue="initialValue"
    :className="className"
    :min="0"
    :useGrouping="false"
    mode="decimal"
  />
</template>

<script setup>
import NumberField from '@/js/components/common/form-fields/NumberField.vue';

defineProps({
  className: { type: String, default: '' },
  initialValue: { type: Number, default: null }
});
</script>