<template>
  <TextField
    :name="name"
    :label="label"
    :className="className"
    :disabled="disabled"
    autocomplete="family-name"
  />
</template>

<script setup>
import TextField from './TextField.vue'

const props = defineProps({
  name: { type: String, default: 'lastName' },
  label: { type: String, default: 'Apellido' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>