<template>
  <FormInputField name="price" label="Precio" initialValue="" :className="className">
    <template #input="{ field }">
      <InputNumber
        v-bind="field"
        inputId="price"
        :min="0"
        :mode="'decimal'"
        :useGrouping="false"
        class="w-100"
      />
    </template>
  </FormInputField>
</template>

<script setup>
import FormInputField from '@/js/components/common//form-fields/FormInputField.vue';
import { InputNumber } from 'primevue';

defineProps({
  className: String
});
</script>