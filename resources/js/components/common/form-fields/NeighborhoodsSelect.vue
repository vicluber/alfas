<template>
  <div class="row">
    <FormField v-slot="$field" name="neighborhood" class="col-12 mb-3">
      <FloatLabel variant="in">
        <AutoComplete
          v-bind="$field"
          :suggestions="filteredNeighborhoods"
          @complete="search"
          optionLabel="name"
          class="w-100"
          inputId="neighborhood_in_label"
          :forceSelection="true"
          dropdown
          placeholder="Selecciona un barrio"
          :loading="isLoading"
        />
        <label for="neighborhood_in_label">Barrio</label>
      </FloatLabel>
      <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ $field?.error?.message }}
      </Message>
    </FormField>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { AutoComplete, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import api from '@/js/services/api'

const neighborhoods = ref([])
const filteredNeighborhoods = ref([])
const isLoading = ref(false)

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredNeighborhoods.value = neighborhoods.value.filter(neighborhood =>
    neighborhood.name.toLowerCase().includes(query)
  )
}

const loadNeighborhoods = async () => {
  isLoading.value = true
  try {
    // This would need to be implemented in the API
    // const response = await api.getNeighborhoods()
    // neighborhoods.value = response.data
    neighborhoods.value = [] // Placeholder until API endpoint is implemented
  } catch (error) {
    console.error('Error loading neighborhoods:', error)
  } finally {
    isLoading.value = false
  }
}

onMounted(async () => {
  await loadNeighborhoods()
})
</script>