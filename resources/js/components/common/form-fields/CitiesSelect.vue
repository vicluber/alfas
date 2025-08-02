<template>
  <div class="row">
    <FormField v-slot="$field" name="destiny" class="col-12 mb-3">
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
        <label for="in_label">Ciudad</label>
      </FloatLabel>
      <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ $field?.error?.message }}
      </Message>
    </FormField>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { AutoComplete, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import { useCityStore } from '@/js/stores/city'

const cityStore = useCityStore()
const cities = computed(() => cityStore.cities)
const filteredCities = ref([])

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredCities.value = cities.value.filter(city =>
    city.name.toLowerCase().includes(query)
  )
}

onMounted(async () => {
  if (!cities.value.length) {
    await cityStore.loadCities()
  }
})
</script>