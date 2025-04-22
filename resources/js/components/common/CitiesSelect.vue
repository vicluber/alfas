<template>
  <FormField v-slot="$field" name="city" class="col-12 bm-3">
    <FloatLabel variant="in">
      <AutoComplete
        v-model="localValue"
        :suggestions="filteredCities"
        @complete="search"
        optionLabel="name"
        placeholder="Seleccioná una ciudad"
        class="w-100"
        dropdown
      />
    </FloatLabel>
    <!-- <Message v-if="$form.city?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.city.error?.message }}</Message> -->
  </FormField>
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
  try {
    const res = await api.getCities()
    console.log('Respuesta de API', res)
    cities.value = res.data.data
  } catch (err) {
    console.error('Error al traer ciudades', err)
    cities.value = []
  }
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
