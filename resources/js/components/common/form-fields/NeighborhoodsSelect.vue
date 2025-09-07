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
import { ref, computed, onMounted } from 'vue'
import { AutoComplete, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import { useNeighborhoodStore } from '@/js/stores/neighborhood'

const neighborhoodStore = useNeighborhoodStore()
const neighborhoods = computed(() => neighborhoodStore.neighborhoods)
const filteredNeighborhoods = ref([])

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredNeighborhoods.value = neighborhoods.value.filter(neighborhood =>
    neighborhood.name.toLowerCase().includes(query)
  )
}

onMounted(async () => {
  if (!neighborhoods.value.length) {
    await neighborhoodStore.loadNeighborhoods()
  }
})
</script>