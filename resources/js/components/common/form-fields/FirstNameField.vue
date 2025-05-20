<template>
  <TextField
    :name="name"
    :label="label"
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
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>