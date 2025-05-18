<template>
  <TextField
    :name="name"
    :label="label"
    :initialValue="initialValue"
    :className="className"
    :disabled="disabled"
    autocomplete="given-name"
  />
</template>

<script setup>
import TextField from './TextField.vue'

const props = defineProps({
  name: { type: String, default: 'firstName' },
  label: { type: String, default: 'Nombre' },
  initialValue: { type: String, default: '' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>