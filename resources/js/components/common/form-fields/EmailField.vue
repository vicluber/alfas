<template>
  <TextField
    :name="name"
    :label="label"
    :className="className"
    :disabled="disabled"
    type="email"
    autocomplete="email"
  />
</template>

<script setup>
import TextField from './TextField.vue';

const props = defineProps({
  name: { type: String, default: 'email' },
  label: { type: String, default: 'Email' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>