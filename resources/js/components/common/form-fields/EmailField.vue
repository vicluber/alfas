<template>
  <TextField
    :name="name"
    :label="label"
    :initialValue="initialValue"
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
  initialValue: { type: String, default: '' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});
</script>