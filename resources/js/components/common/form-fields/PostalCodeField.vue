<template>
  <NumberField
    name="postalCode"
    label="Código postal"
    :initialValue="initialValue"
    :className="className"
    :disabled="disabled"
    :min="0"
    :useGrouping="false"
    mode="decimal"
  />
</template>

<script setup>
import NumberField from '@/js/components/common/form-fields/NumberField.vue';

defineProps({
  className: { type: String, default: '' },
  initialValue: { type: Number, default: null },
  disabled: { type: Boolean, default: false }
});
</script>