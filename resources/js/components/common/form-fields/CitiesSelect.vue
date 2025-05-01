<template>
  <div class="row">
    <FormField v-slot="$field" name="cities" class="col-12 mb-3">
      <FloatLabel variant="in">
        <AutoComplete
          v-bind="$field"
          :suggestions="filteredCities"
          @complete="search"
          optionLabel="name"
          class="w-100"
          inputId="in_label" 
          :forceSelection="true"
          dropdown
        />
        <label for="in_label">Ciudad de destino</label>
      </FloatLabel>
      <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ $field?.error?.message }}
      </Message>
    </FormField>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { AutoComplete, FloatLabel, Message } from 'primevue'
import api from '@/js/services/api'
import { FormField } from '@primevue/forms'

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
    filteredCities.value = []
  }
}

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredCities.value = cities.value.filter(city =>
    city.name.toLowerCase().includes(query)
  )
}

fetchCities()
</script>