<template>
  <SearchBar 
    placeholder="Buscar agencia por id, nombre, email o número fiscal..."
    :option-label="option => `${option.id} - ${option.name} ${option.company_email ? '(' + option.company_email + ')' : ''}`"
    :onItemSelect="onItemSelect"
    :initialData="agencies"
  />
</template>

<script setup>
import SearchBar from '@/js/components/common/SearchBar.vue';

const { agencies } = defineProps({
  agencies: { type: Array, required: true }
});

const emit = defineEmits(['select']);

const onItemSelect = (e) => {
  const id = e.value.id
  emit('select', e.value);
  e.value = null;
}
</script>