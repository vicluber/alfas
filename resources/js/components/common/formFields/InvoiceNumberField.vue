<template>
  <FormInputField name="invoiceNumber" label="Numero de factura" initialValue="" :className="className">
    <template #input="{ field }">
      <InputNumber 
        v-bind="field" 
        inputId="invoiceNumber" 
        :min="0"
        :max="100000"
        :mode="'decimal'"
        :useGrouping="false"
        class="w-100"
      />
    </template>
  </FormInputField>
</template>

<script setup>

import { InputNumber } from 'primevue';
import FormInputField from './FormInputField.vue';

defineProps({
  className: String
})

</script>