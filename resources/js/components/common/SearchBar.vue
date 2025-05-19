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
  initialData: { type: [Object, null], required: true },

  onItemSelect: Function,
});

const autoCompleteComponent = ref(null);
const filtered = ref([]);
const nodes = ref([]);

watch(
  () => props.initialData,
  (newVal) => {
    if (newVal && Array.isArray(newVal.data)) {
      nodes.value = newVal.data;
    } else {
      nodes.value = [];
    }
  },
  { immediate: true, deep: true }
);


const onSearch = (event) => {
  const query = event.query?.toLowerCase() ?? '';
  filtered.value = nodes.value.filter(item =>
    props.optionLabel(item)?.toLowerCase().includes(query)
  );
};
</script>
