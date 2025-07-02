<template>
  <div class="row">
    <FormField v-slot="$field" name="destination" class="col-12 mb-3">
      <FloatLabel variant="in">
        <AutoComplete
          v-bind="$field"
          :suggestions="filteredDestinations"
          @complete="search"
          optionLabel="name"
          class="w-100"
          inputId="destination_in_label"
          :forceSelection="true"
          dropdown
        />
        <label for="destination_in_label">Destino</label>
      </FloatLabel>
      <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ $field?.error?.message }}
      </Message>
    </FormField>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue';
import { AutoComplete, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';
import { useDestinationStore } from '@/js/stores/destination';

const destinationStore = useDestinationStore();
const destinations = computed(() => destinationStore.destinations);
const filteredDestinations = ref([]);

const search = (event) => {
  const query = event.query.toLowerCase();
  filteredDestinations.value = destinations.value.filter(dest =>
    dest.name.toLowerCase().includes(query)
  );
};
</script>
