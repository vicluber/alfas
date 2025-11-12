<template>
  <div>
    <CountrySelect @select="onCountrySelect" />

    <transition name="slide-down">
      <FormField v-if="showState" v-slot="stateField" name="state" :class="`${stateClassName} mb-3`">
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
    </transition>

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
            :disabled="!selectedState || isCABAState"
            :modelValue="selectedCity"
            @item-select="onCitySelect"
          />
          <label for="city_in_label">Ciudad</label>
        </FloatLabel>
        <Message v-if="isCABAState" class="mt-2" severity="info" size="small" variant="simple">
          Ciudad seleccionada automáticamente para CABA
        </Message>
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
            :disabled="!selectedCity"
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
import { useNeighborhoodStore } from '@/js/stores/neighborhood'
import CountrySelect from './CountrySelect.vue'

const props = defineProps({
  stateClassName: { type: String, default: 'col-12' },
  cityClassName: { type: String, default: 'col-12' },
  neighborhoodClassName: { type: String, default: 'col-12' },
})

const emit = defineEmits(['country-selected', 'state-selected', 'city-selected', 'neighborhood-selected'])

const stateStore = useStateStore()
const cityStore = useCityStore()
const neighborhoodStore = useNeighborhoodStore()

const states = computed(() => stateStore.states)
const cities = computed(() => cityStore.cities)
const neighborhoods = computed(() => neighborhoodStore.neighborhoods)

const filteredStates = ref([])
const filteredCities = ref([])
const filteredNeighborhoods = ref([])
const selectedState = ref(null)
const selectedCity = ref(null)

// Check if selected state is CABA (state_id = 1)
const isCABAState = computed(() => selectedState.value?.id === 1)

const showState = ref(false)
const showCity = ref(false)
const showNeighborhood = ref(false)

const onCountrySelect = (country) => {
  const isArgentina = country && (country.id === 7 || country.country_name === 'Argentina')
  showState.value = isArgentina
  showCity.value = false
  showNeighborhood.value = false
  selectedState.value = null
  selectedCity.value = null
  emit('country-selected', country)
}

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
  let result = neighborhoods.value
  if (selectedCity.value) {
    result = result.filter(neighborhood => neighborhood.city_id === selectedCity.value.id)
  }
  filteredNeighborhoods.value = result.filter(neighborhood =>
    normalizeText(neighborhood.name).includes(query)
  )
}

const onStateSelect = (event) => {
  selectedState.value = event.value
  filteredCities.value = cities.value.filter(city => city.state_id === event.value.id)
  showCity.value = true
  showNeighborhood.value = false
  
  // If CABA state is selected, automatically select the C.A.B.A. city
  if (event.value.id === 1) { // CABA state
    const cabaCity = cities.value.find(city => city.id === 2755) // C.A.B.A. city
    if (cabaCity) {
      selectedCity.value = cabaCity
      // Trigger city selection logic and emit event
      emit('city-selected', cabaCity)
      onCitySelect({ value: cabaCity })
    }
  } else {
    selectedCity.value = null
  }
  
  emit('state-selected', event.value)
}

const onCitySelect = (event) => {
  selectedCity.value = event.value
  // Only show neighborhoods for C.A.B.A (city id 2755)
  if (event.value.id === 2755) {
    filteredNeighborhoods.value = neighborhoods.value.filter(neighborhood => neighborhood.city_id === event.value.id)
    showNeighborhood.value = true
  } else {
    showNeighborhood.value = false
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
  showState.value = false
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
  if (!neighborhoods.value.length) {
    await neighborhoodStore.loadNeighborhoods()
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

