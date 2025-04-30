<template>
  <FormInputField name="email" label="Email" initialValue="" :className="className">
    <template #input="{ field }">
      <InputText v-bind="field" inputId="email" class="w-100" />
    </template>
  </FormInputField>
</template>

<script setup>
import FormInputField from '@/js/components/common//form-fields/FormInputField.vue';
import { InputText } from 'primevue';

defineProps({
  className: String
});
</script>