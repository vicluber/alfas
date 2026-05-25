<template>
  <div class="row">
    <FormField v-slot="$field" :name="name" class="col-12 mb-3">
      <FloatLabel variant="in">
        <AutoComplete
          v-bind="$field"
          :suggestions="filteredCities"
          @complete="search"
          optionLabel="name"
          class="w-100"
          :inputId="inputId"
          :forceSelection="true"
        />
        <label :for="inputId">{{ label }}</label>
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

const props = defineProps({
  name:  { type: String, default: 'destiny' },
  label: { type: String, default: 'Ciudad' },
})

const inputId = computed(() => `cities-select-${props.name}`)

const cityStore = useCityStore()
const cities = computed(() => cityStore.cities)
const filteredCities = ref([])

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredCities.value = cities.value
    .filter(city => city.name.toLowerCase().includes(query))
    .slice(0, 20)
}

onMounted(async () => {
  if (!cities.value.length) {
    await cityStore.loadCities()
  }
})
</script>