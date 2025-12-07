<template>
  <SearchBar 
    placeholder="Buscar persona por email o nombre..."
    :option-label="option => `${option.user?.email || 'Sin email'} - ${option.last_name} ${option.first_name}`"
    :onItemSelect="onItemSelect"
    :initialData="people"
  />
</template>

<script setup>
import SearchBar from '@/js/components/common/SearchBar.vue';

const { people } = defineProps({
  people: { type: Array, required: true }
});

const emit = defineEmits(['select']);

const onItemSelect = (e) => {
  const id = e.value.id
  emit('select', e.value);
  e.value = null;
}
</script>
