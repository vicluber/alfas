<template>
  <SearchBar
    placeholder="Buscar usuario por id o por nombre..."
    :option-label="option => `${option.id} - ${option.username}`"
    :onItemSelect="onItemSelect"
    :initialData="users"
  />
</template>

<script setup>
import SearchBar from '@/js/components/common/SearchBar.vue';

const emit = defineEmits(['select']);

const { users } = defineProps({
  users: {
    type: [Object, null],
    default: null,
  },
});

const onItemSelect = (e) => {
  emit('select', e.value);
  e.value = null;
};
</script>
