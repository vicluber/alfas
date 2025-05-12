<template>
  <FormInputField :name="name" :label="label" :initialValue="initialValue" :className="className">
    <template #input="{ field }">
      <InputNumber v-bind="field" :inputId="inputId" :min="0" mode="decimal" :useGrouping="false" class="w-100" />
    </template>
  </FormInputField>
</template>

<script setup>
import { InputNumber } from 'primevue'
import FormInputField from '@/js/components/common/form-fields/FormInputField.vue'

defineProps({ name: String, label: String, inputId: String, initialValue: String, className: String })
</script>