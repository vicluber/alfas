<template>
    <FormInputField name="address" label="Direccion" initialValue="" :className="className">
      <template #input="{ field }">
        <InputText v-bind="field" inputId="address" class="w-100" />
      </template>
    </FormInputField>
</template>

<script setup>
import FormInputField from '@/js/components/common/formFields/FormInputField.vue';
import { InputText } from 'primevue';

defineProps({
  className: String
});
</script>