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
import { ref, onMounted } from 'vue';
import { AutoComplete } from 'primevue';

const { placeholder, optionLabel, getApiRequest, onItemSelect } = defineProps({
  placeholder: String,
  optionLabel: Function,
  getApiRequest: Function,
  onItemSelect: Function,
});

const autoCompleteComponent = ref(null);

const filtered = ref([]);
const nodes = ref([]);

const onSearch = (event) => {
  const query = event.query?.toLowerCase() ?? '';
  filtered.value = nodes.value.filter(item =>
    item.label.toLowerCase().includes(query)
  );
};

onMounted(async () => {
  try {
    const res = await getApiRequest();
    console.log(res);
    nodes.value = res.data.data.map(node => ({
      ...node,
      label: optionLabel(node),
    }));
  } catch (e) {
    console.error('Error fetching SearchBar:', e);
  }
});
</script>
