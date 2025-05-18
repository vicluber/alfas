<template>
  <SearchBar 
    placeholder="Buscar agencia por id o por nombre..."
    :option-label="option => `${option.id } - ${option.name}`"
    :onItemSelect="onItemSelect"
    :initialData="agencies"
  />
</template>

<script setup>
import api from '@/js/services/api';
import SearchBar from '@/js/components/common/SearchBar.vue';

const emit = defineEmits(['select']);

const { agencies } = defineProps({
  agencies: {
    type: [Object, null],
    default: null
  }
});

const onItemSelect = (e) => {
  const id = e.value.id
  emit('select', e.value);
  e.value = null;
}

</script>
