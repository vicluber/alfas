<template>
  <AutoComplete
    ref="autoCompleteComponent"
    :suggestions="filtered"
    @complete="onSearch"
    :optionLabel="optionLabel"
    :placeholder="placeholder"
    :inputStyle="{ width: '100%' }"
    @item-select="onItemSelect"
    class="w-100"
  >
    <template #option="slotProps">
      <div class="d-flex justify-content-between">
        <span>{{ optionLabel(slotProps.option) }}</span>
      </div>
    </template>
  </AutoComplete>
</template>

<script setup>
import { ref, watch } from 'vue';
import { AutoComplete } from 'primevue';

const props = defineProps({
  placeholder: String,
  optionLabel: Function,
  initialData: { type: [Array, Object], required: true }, // puede venir como array o ref
  onItemSelect: Function,
});

const autoCompleteComponent = ref(null);
const filtered = ref([]);
const nodes = ref([]);

// Maneja si initialData viene como array o como ref
watch(
  () => (Array.isArray(props.initialData) ? props.initialData : props.initialData?.value),
  (newData) => {
    if (!Array.isArray(newData)) return;
    nodes.value = newData.map(node => ({
      ...node,
      label: props.optionLabel(node),
    }));
  },
  { immediate: true }
);

const onSearch = (event) => {
  const query = event.query?.toLowerCase() ?? '';
  filtered.value = nodes.value.filter(item =>
    item.label.toLowerCase().includes(query)
  );
};
</script>
