<template>
  <SearchBar 
    placeholder="Buscar persona por id o por nombre..."
    :option-label="option => `${option.id } - ${option.last_name} ${option.first_name}`"
    :getApiRequest="api.getPeople"
    :onItemSelect="onItemSelect"
    :initialData="people"
  />
</template>

<script setup>
import api from '@/js/services/api';
import SearchBar from '@/js/components/common/SearchBar.vue';

const { people } = defineProps({
  people: { type: Object, required: true }
});

const emit = defineEmits(['select']);

const onItemSelect = (e) => {
  const id = e.value.id
  emit('select', e.value);
  e.value = null;
}
</script>