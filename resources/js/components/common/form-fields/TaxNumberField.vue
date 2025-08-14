<template>
  <TextField
    name="taxNumber"
    label="CUIT"
    :className="className"
    :disabled="disabled"
    placeholder="20-12345678-9"
  />
</template>

<script setup>
import TextField from '@/js/components/common/form-fields/TextField.vue';

defineProps({
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false }
});
</script>