<template>
  <FormField v-slot="$field" :name="name" :class="`${className} mb-3`">
    <FloatLabel variant="in">
      <MultiSelect
        v-bind="$field"
        :inputId="name"
        :options="categoriesStore.categoriesForSelect"
        optionLabel="label"
        optionValue="value"
        :disabled="disabled || categoriesStore.isLoading"
        :loading="categoriesStore.isLoading"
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
import { onMounted } from 'vue'

const categoriesStore = useCategoriesStore()

const props = defineProps({
  name: { type: String, default: 'categories' },
  label: { type: String, default: 'Categorías' },
  className: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
});

// Load categories when component mounts (only if not already loaded)
onMounted(async () => {
  if (!categoriesStore.isLoaded && !categoriesStore.isLoading) {
    try {
      await categoriesStore.loadActiveCategories();
    } catch (error) {
      console.error('Error loading categories for form field:', error);
    }
  }
});
</script>