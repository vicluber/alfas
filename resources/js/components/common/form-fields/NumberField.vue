<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <InitialValueBlocker>
      <InputNumber
        v-bind="$field"
        :inputId="name + '_in_label'"
        class="w-100"
        :disabled="disabled"
        :placeholder="placeholder"
        :min="min"
        :max="max"
        :step="1"
        :useGrouping="useGrouping"
        :mode="mode"
        :currency="currency"
        :locale="locale"
        :minFractionDigits="minFractionDigits"
        :maxFractionDigits="maxFractionDigits"
        :autocomplete="autocomplete"
        @update:modelValue="onValueUpdate"
      />
      </InitialValueBlocker>
      <label :for="name + '_in_label'">{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { inject, provide } from 'vue';
import { InputNumber, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';

const InitialValueBlocker = {
  setup(_, { slots }) {
    const $pcForm = inject('$pcForm', undefined)
    if ($pcForm) {
      provide('$pcForm', new Proxy($pcForm, {
        get(target, key) {
          if (key === 'initialValues') {
            return new Proxy({}, { get: (_, field) => target.getFieldState(field)?.value })
          }
          const val = target[key]
          return typeof val === 'function' ? val.bind(target) : val
        }
      }))
    }
    return () => slots.default?.()
  }
};

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  placeholder: { type: String, default: '' },
  min: { type: Number, default: 0 },
  max: { type: Number, default: null },
  mode: { type: String, default: 'decimal' },
  currency: { type: String, default: 'ARS' },
  locale: { type: String, default: 'es-AR' },
  useGrouping: { type: Boolean, default: false },
  autocomplete: { type: String, default: 'off' },
  minFractionDigits: { type: Number, default: 0 },
  maxFractionDigits: { type: Number, default: 0 },
});

const emit = defineEmits(['value-change']);

const onValueUpdate = (val) => {
  emit('value-change', val);
};
</script>