<template>
  <TextField
    name="password"
    label="Contraseña"
    type="password"
    :className="className"
    :disabled="disabled"
  />
</template>

<script setup>
import TextField from '@/js/components/common/form-fields/TextField.vue';

defineProps({
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false }
});
</script>