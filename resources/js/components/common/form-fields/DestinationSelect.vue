<template>
  <div>
    <!-- State Selection -->
    <FormField v-slot="stateField" name="destination_state" :class="`${stateClassName} mb-3`">
      <FloatLabel variant="in">
        <AutoComplete
          v-bind="stateField"
          :suggestions="filteredStates"
          @complete="searchState"
          optionLabel="name"
          class="w-100"
          inputId="destination_state_in_label"
          :forceSelection="true"
          dropdown
          :disabled="isLoading"
          @item-select="onStateSelect"
        />
        <label for="destination_state_in_label">Provincia</label>
      </FloatLabel>
      <Message v-if="stateField?.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ stateField?.error?.message }}
      </Message>
    </FormField>

    <!-- City Selection -->
    <transition name="slide-down">
      <FormField v-if="showCity" v-slot="cityField" name="destination" :class="`${cityClassName} mb-3`">
        <FloatLabel variant="in">
          <AutoComplete
            ref="cityAutoComplete"
            v-bind="cityField"
            :suggestions="filteredCities"
            @complete="searchCity"
            optionLabel="name"
            class="w-100"
            inputId="destination_in_label"
            :forceSelection="true"
            dropdown
            :disabled="!selectedState"
            @item-select="onCitySelect"
          />
          <label for="destination_in_label">Ciudad</label>
        </FloatLabel>
        <Message v-if="cityField?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ cityField?.error?.message }}
        </Message>
      </FormField>
    </transition>

    <!-- Neighborhood Selection (only for CABA) -->
    <transition name="slide-down">
      <FormField v-if="showNeighborhood" v-slot="neighborhoodField" name="destination_neighborhood" :class="`${neighborhoodClassName} mb-3`">
        <FloatLabel variant="in">
          <AutoComplete
            v-bind="neighborhoodField"
            :suggestions="filteredNeighborhoods"
            @complete="searchNeighborhood"
            optionLabel="name"
            class="w-100"
            inputId="destination_neighborhood_in_label"
            :forceSelection="true"
            dropdown
            :disabled="!selectedCity"
            @item-select="onNeighborhoodSelect"
          />
          <label for="destination_neighborhood_in_label">Barrio</label>
        </FloatLabel>
        <Message v-if="neighborhoodField?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ neighborhoodField?.error?.message }}
        </Message>
      </FormField>
    </transition>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, nextTick } from 'vue';
import { AutoComplete, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';
import { useDestinationStore } from '@/js/stores/destination';
import { usePeopleStore } from '@/js/stores/people';
import { storeToRefs } from 'pinia';

const props = defineProps({
  stateClassName: { type: String, default: 'col-12' },
  cityClassName: { type: String, default: 'col-12' },
  neighborhoodClassName: { type: String, default: 'col-12' },
});

const emit = defineEmits(['state-selected', 'city-selected', 'neighborhood-selected']);

const destinationStore = useDestinationStore();
const peopleStore = usePeopleStore();
const { currentPerson } = storeToRefs(peopleStore);

const states = computed(() => destinationStore.states);
const cities = computed(() => destinationStore.cities);
const neighborhoods = computed(() => destinationStore.neighborhoods);
const isLoading = computed(() => destinationStore.isLoading);

const filteredStates = ref([]);
const filteredCities = ref([]);
const filteredNeighborhoods = ref([]);
const selectedState = ref(null);
const selectedCity = ref(null);
const cityAutoComplete = ref(null);

const showCity = ref(false);
const showNeighborhood = ref(false);

// Function to normalize text by removing accents and converting to lowercase
const normalizeText = (text) => {
  return text
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
};

const searchState = (event) => {
  const query = normalizeText(event.query);
  filteredStates.value = states.value.filter(state =>
    normalizeText(state.name).includes(query)
  );
};

const searchCity = (event) => {
  const query = normalizeText(event.query);
  let result = destinationStore.citiesByState(selectedState.value?.id || null);
  filteredCities.value = result.filter(city =>
    normalizeText(city.name).includes(query)
  );
};

const searchNeighborhood = (event) => {
  const query = normalizeText(event.query);
  let result = destinationStore.neighborhoodsByCity(selectedCity.value?.id || null);
  filteredNeighborhoods.value = result.filter(neighborhood =>
    normalizeText(neighborhood.name).includes(query)
  );
};

const onStateSelect = (event) => {
  selectedState.value = event.value;
  filteredCities.value = destinationStore.citiesByState(event.value.id);
  showCity.value = true;
  showNeighborhood.value = false;
  selectedCity.value = null;
  emit('state-selected', event.value);

  // Auto-select C.A.B.A city when CABA state is selected (state_id = 1)
  if (event.value.id === 1) {
    const cabaCity = filteredCities.value.find(city => city.id === 2755);
    if (cabaCity) {
      // Auto-select C.A.B.A city
      selectedCity.value = cabaCity;
      
      // Wait for DOM update then set the AutoComplete value
      nextTick(() => {
        if (cityAutoComplete.value) {
          cityAutoComplete.value.writeValue(cabaCity);
        }
      });
      
      // Check if CABA has neighborhoods with businesses
      if (cabaCity.id === 2755) {
        filteredNeighborhoods.value = destinationStore.neighborhoodsByCity(cabaCity.id);
        showNeighborhood.value = filteredNeighborhoods.value.length > 0;
      }
      
      // Emit the city selection event
      emit('city-selected', cabaCity);
    }
  }
};

const onCitySelect = (event) => {
  selectedCity.value = event.value;
  // Only show neighborhoods for C.A.B.A (city id 2755)
  if (event.value.id === 2755) {
    filteredNeighborhoods.value = destinationStore.neighborhoodsByCity(event.value.id);
    showNeighborhood.value = true;
  } else {
    showNeighborhood.value = false;
  }
  emit('city-selected', event.value);
};

const onNeighborhoodSelect = (event) => {
  emit('neighborhood-selected', event.value);
};

const resetForm = () => {
  selectedState.value = null;
  selectedCity.value = null;
  filteredStates.value = [];
  filteredCities.value = [];
  filteredNeighborhoods.value = [];
  showCity.value = false;
  showNeighborhood.value = false;
};

defineExpose({
  resetForm
});

// Load destinations based on associated agency/business alfa module (fallback to all)
onMounted(async () => {
  try {
    const moduleId =
      currentPerson.value?.agency?.alfa_module_id ??
      currentPerson.value?.business?.alfa_module_id ??
      null;
    await destinationStore.loadDestinations(moduleId);
  } catch (error) {
    console.error('Error loading destinations:', error);
  }
});
</script>

<style scoped>
.slide-down-enter-active,
.slide-down-leave-active {
  transition: max-height 0.3s ease, opacity 0.3s ease;
  overflow: hidden;
}
.slide-down-enter-from,
.slide-down-leave-to {
  max-height: 0;
  opacity: 0;
}
.slide-down-enter-to,
.slide-down-leave-from {
  max-height: 500px;
  opacity: 1;
}
</style>
