<template>
  <div class="p-3 component-main">
    <Form
      v-slot="$form"
      :resolver="yupResolver(resolver)"
      :validateOnSubmit="true"
      :initialValues="initialValues"
      :autocomplete="autocomplete"
      @submit="handleSubmit"
      ref="formRef"
      :class="['w-100', className]"
    >
      <slot :$form="$form"></slot>
    </Form>
  </div>
</template>

<script setup>
import { Form } from '@primevue/forms';
import { resolver } from '@/js/validations/formValidations.js';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { ref } from 'vue';

const props = defineProps({
  showSubmit: { type: Boolean, default: true },
  className: { type: String, default: '' },
  initialValues: { type: Object, default: () => ({}) },
  autocomplete: { type: String, default: 'off' },
  resetOnSubmit: { type: Boolean, default: true },
});

const emit = defineEmits(['submit']);
const formRef = ref(null);

defineExpose({
  resetForm: () => formRef.value?.reset(),
});

function handleSubmit(form) {
  if (!form.valid) {
    return;
  }

  const formValues = {};
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }

  emit('submit', formValues);
  if (props.resetOnSubmit) {
    form.reset();
  }
}
</script>