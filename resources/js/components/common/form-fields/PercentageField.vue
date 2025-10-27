<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <div class="percentage-input-wrapper">
        <InputNumber
          v-bind="$field"
          :inputId="name + '_in_label'"
          class="w-100 percentage-input"
          :disabled="disabled"
          :placeholder="placeholder"
          :min="min"
          :max="max"
          :step="step"
          :useGrouping="false"
          mode="decimal"
          :minFractionDigits="minFractionDigits"
          :maxFractionDigits="maxFractionDigits"
          :autocomplete="autocomplete"
        />
        <span class="percentage-suffix">%</span>
      </div>
      <label :for="name + '_in_label'">{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { InputNumber, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';

const props = defineProps({
  name: { type: String, required: true },
  label: { type: String, required: true },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
  placeholder: { type: String, default: '' },
  min: { type: Number, default: 0 },
  max: { type: Number, default: 100 },
  step: { type: Number, default: 0.01 },
  autocomplete: { type: String, default: 'off' },
  minFractionDigits: { type: Number, default: 0 },
  maxFractionDigits: { type: Number, default: 2 },
});
</script>

<style lang="scss" scoped>
.percentage-input-wrapper {
  position: relative;
  display: flex;
  align-items: center;
  
  .percentage-input {
    :deep(.p-inputnumber-input) {
      padding-right: 2.5rem !important;
    }
  }
  
  .percentage-suffix {
    position: absolute;
    right: 1rem;
    top: 50%;
    transform: translateY(-50%);
    color: #6c757d;
    font-weight: 600;
    pointer-events: none;
    user-select: none;
    z-index: 10;
    font-size: 0.9rem;
  }
}
</style>

