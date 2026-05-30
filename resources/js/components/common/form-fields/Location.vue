<template>
  <div>
    <!-- Country is always Argentina, no selection needed -->
    <FormField v-slot="stateField" name="state" :class="`${stateClassName} mb-3`">
        <FloatLabel variant="in">
          <AutoComplete
            v-bind="stateField"
            :suggestions="filteredStates"
            @complete="searchState"
            optionLabel="name"
            class="w-100"
            inputId="state_in_label"
            :forceSelection="true"
            dropdown
            @item-select="onStateSelect"
          />
          <label for="state_in_label">Provincia</label>
        </FloatLabel>
        <Message v-if="stateField?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ stateField?.error?.message }}
        </Message>
      </FormField>

    <transition name="slide-down">
      <FormField v-if="showCity" v-slot="cityField" name="city" :class="`${cityClassName} mb-3`">
        <FloatLabel variant="in">
          <AutoComplete
            v-bind="cityField"
            :suggestions="filteredCities"
            @complete="searchCity"
            optionLabel="name"
            class="w-100"
            inputId="city_in_label"
            :forceSelection="true"
            dropdown
            :disabled="!selectedState"
            @item-select="onCitySelect"
          />
          <label for="city_in_label">Ciudad</label>
        </FloatLabel>
        <Message v-if="cityField?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ cityField?.error?.message }}
        </Message>
      </FormField>
    </transition>

    <transition name="slide-down">
      <FormField v-if="showNeighborhood" v-slot="neighborhoodField" name="neighborhood" :class="`${neighborhoodClassName} mb-3`">
        <FloatLabel variant="in">
          <AutoComplete
            v-bind="neighborhoodField"
            :suggestions="filteredNeighborhoods"
            @complete="searchNeighborhood"
            optionLabel="name"
            class="w-100"
            inputId="neighborhood_in_label"
            :forceSelection="true"
            dropdown
            :disabled="!selectedCity || isLoadingNeighborhoods"
            @item-select="onNeighborhoodSelect"
          />
          <label for="neighborhood_in_label">Barrio</label>
        </FloatLabel>
        <Message v-if="neighborhoodField?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ neighborhoodField?.error?.message }}
        </Message>
      </FormField>
    </transition>

  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { AutoComplete, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import { useStateStore } from '@/js/stores/state'
import { useCityStore } from '@/js/stores/city'
import api from '@/js/services/api'

const props = defineProps({
  stateClassName: { type: String, default: 'col-12' },
  cityClassName: { type: String, default: 'col-12' },
  neighborhoodClassName: { type: String, default: 'col-12' },
})

const emit = defineEmits(['state-selected', 'city-selected', 'neighborhood-selected'])

const stateStore = useStateStore()
const cityStore = useCityStore()

const states = computed(() => stateStore.states)
const cities = computed(() => cityStore.cities)

const filteredStates = ref([])
const filteredCities = ref([])
const filteredNeighborhoods = ref([])
const localNeighborhoods = ref([])
const selectedState = ref(null)
const selectedCity = ref(null)
const isLoadingNeighborhoods = ref(false)

const showCity = ref(false)
const showNeighborhood = ref(false)

// Function to normalize text by removing accents and converting to lowercase
const normalizeText = (text) => {
  return text
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
}

const searchState = (event) => {
  const query = normalizeText(event.query)
  filteredStates.value = states.value.filter(state =>
    normalizeText(state.name).includes(query)
  )
}

const searchCity = (event) => {
  const query = normalizeText(event.query)
  let result = cities.value
  if (selectedState.value) {
    result = result.filter(city => city.state_id === selectedState.value.id)
  }
  filteredCities.value = result.filter(city =>
    normalizeText(city.name).includes(query)
  )
}

const searchNeighborhood = (event) => {
  const query = normalizeText(event.query)
  filteredNeighborhoods.value = localNeighborhoods.value.filter(neighborhood =>
    normalizeText(neighborhood.name).includes(query)
  )
}

const onStateSelect = (event) => {
  selectedState.value = event.value
  filteredCities.value = cities.value.filter(city => city.state_id === event.value.id)
  showCity.value = true
  showNeighborhood.value = false
  selectedCity.value = null
  emit('state-selected', event.value)
}

// Cities that have real (non-generic) neighborhoods seeded.
// Add new city IDs here when expanding neighborhood support to more cities.
const NEIGHBORHOOD_CITIES = [
  2755,  // C.A.B.A
  21415, // Córdoba Capital
  12452, // Santa Fe Capital
  16549, // Rosario
  16501, // Mar del Plata
]

const onCitySelect = async (event) => {
  selectedCity.value = event.value
  if (NEIGHBORHOOD_CITIES.includes(event.value.id)) {
    isLoadingNeighborhoods.value = true
    try {
      const res = await api.getNeighborhoodsByCity(event.value.id)
      localNeighborhoods.value = res.data.data || res.data
      filteredNeighborhoods.value = localNeighborhoods.value
    } finally {
      isLoadingNeighborhoods.value = false
    }
    showNeighborhood.value = true
  } else {
    showNeighborhood.value = false
    localNeighborhoods.value = []
    filteredNeighborhoods.value = []
  }
  emit('city-selected', event.value)
}

const onNeighborhoodSelect = (event) => {
  emit('neighborhood-selected', event.value)
}

const resetForm = () => {
  selectedState.value = null
  selectedCity.value = null
  filteredStates.value = []
  filteredCities.value = []
  filteredNeighborhoods.value = []
  localNeighborhoods.value = []
  showCity.value = false
  showNeighborhood.value = false
}

defineExpose({
  resetForm
})

onMounted(async () => {
  if (!states.value.length) {
    await stateStore.loadStates()
  }
  if (!cities.value.length) {
    await cityStore.loadCities()
  }
})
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

