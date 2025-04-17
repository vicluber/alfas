<template>
  <AutoComplete
    v-model="localValue"
    :suggestions="filteredCities"
    @complete="search"
    optionLabel="name"
    placeholder="Seleccioná una ciudad"
    class="w-100"
    dropdown=""
  />
</template>

<script setup>
import { ref, watch } from 'vue'
import { AutoComplete } from 'primevue'
import api from '@/js/services/api';

const props = defineProps({
  modelValue: Object,
})

const emit = defineEmits(['update:modelValue'])
const localValue = ref(props.modelValue)

const cities = ref([])
const filteredCities = ref([])

const fetchCities = async () => {
  cities.value = await api.getCities()
  console.log('Cities', cities.value)
}

watch(() => props.modelValue, (val) => {
  localValue.value = val
})

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredCities.value = cities.value.filter(city =>
    city.name.toLowerCase().includes(query)
  )
}

watch(() => props.modelValue, (val) => {
  emit('update:modelValue', val)
})

fetchCities()
</script>
