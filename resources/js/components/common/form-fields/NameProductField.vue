<template>
  <FormInputField name="nameProduct" label="Nombre" initialValue="" :className="className">
    <template #input="{ field }">
      <InputText v-bind="field" inputId="nameProduct" class="w-100" />
    </template>
  </FormInputField>
</template>

<script setup>
import FormInputField from './FormInputField.vue'
import { InputText } from 'primevue'

defineProps({
  className: String
})
</script>