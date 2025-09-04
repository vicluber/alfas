<template>
  <SearchBar 
    placeholder="Buscar negocio por id, nombre o número fiscal..."
    :option-label="option => `${option.id} - ${option.name} ${option.tax_number ? '(' + option.tax_number + ')' : ''}`"
    :onItemSelect="onItemSelect"
    :initialData="businesses"
  />
</template>

<script setup>
import SearchBar from '@/js/components/common/SearchBar.vue';

const { businesses } = defineProps({
  businesses: { type: Array, required: true }
});

const emit = defineEmits(['select']);

const onItemSelect = (e) => {
  const id = e.value.id
  emit('select', e.value);
  e.value = null;
}
</script>