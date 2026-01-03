<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <MultiSelect
        v-bind="$field"
        :inputId="name"
        :options="options"
        optionLabel="label"
        optionValue="value"
        :disabled="disabled || isLoading || !alfaModuleId"
        :loading="isLoading"
        fluid
        class="w-100"
        :maxSelectedLabels="3"
        :selectedItemsLabel="'{0} categorías seleccionadas'"
        :showToggleAll="false"
      />
      <label :for="name">{{ label }}</label>
    </FloatLabel>
    <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
      {{ $field?.error?.message }}
    </Message>
  </FormField>
</template>

<script setup>
import { MultiSelect, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import { useCategoriesStore } from '@/js/stores/categories.js'
import { computed, watch } from 'vue'

const categoriesStore = useCategoriesStore()

const props = defineProps({
  alfaModuleId: { type: [Number, String], required: true },
  name: { type: String, default: 'categories' },
  label: { type: String, default: 'Categorías' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});

const options = computed(() => (
  categoriesStore.categoriesForSelectByModule(props.alfaModuleId)
));

const isLoading = computed(() => {
  const key = String(props.alfaModuleId ?? '');
  return !!categoriesStore.isLoadingByModule[key];
});

watch(
  () => props.alfaModuleId,
  async (newId) => {
    if (!newId) return;
    if (!categoriesStore.isLoadingByModule[String(newId)]) {
      await categoriesStore.loadActiveCategoriesByModule(newId);
    }
  },
  { immediate: true }
);
</script>
