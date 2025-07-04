<template>
  <FormInputField name="description" label="Descripcion" :className="className">
    <template #input="{ field }">
      <InputText v-bind="field" inputId="description" class="w-100" />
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