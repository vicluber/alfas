<template>
  <FormInputField name="postalCode" label="Codigo postal" initialValue="" :className="className">
    <template #input="{ field }">
      <InputNumber
        v-bind="field"
        inputId="postalCode"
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
import FormInputField from '@/js/components/common/formFields/FormInputField.vue';
import { InputNumber } from 'primevue';

defineProps({
  className: String
});
</script>