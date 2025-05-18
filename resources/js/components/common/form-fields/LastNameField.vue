<template>
  <TextField
    :name="name"
    :label="label"
    :initialValue="initialValue"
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
  initialValue: { type: String, default: '' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>