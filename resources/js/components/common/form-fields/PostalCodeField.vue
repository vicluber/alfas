<template>
  <NumberField
    name="postalCode"
    label="Código postal"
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
  disabled: { type: Boolean, default: false }
});
</script>