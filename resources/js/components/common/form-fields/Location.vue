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
      <div v-if="showAddress" class="row">
        <AddressField :className="addressClassName" />
        <PostalCodeField :className="postalCodeClassName" />
      </div>
    </transition>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { AutoComplete, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import { useStateStore } from '@/js/stores/state'
import { useCityStore } from '@/js/stores/city'
import CountrySelect from './CountrySelect.vue'
import AddressField from './AddressField.vue'
import PostalCodeField from './PostalCodeField.vue'

const props = defineProps({
  stateClassName: { type: String, default: 'col-12' },
  cityClassName: { type: String, default: 'col-12' },
  addressClassName: { type: String, default: 'col-6' },
  postalCodeClassName: { type: String, default: 'col-6' },
})

const emit = defineEmits(['country-selected', 'state-selected', 'city-selected'])

const stateStore = useStateStore()
const cityStore = useCityStore()

const states = computed(() => stateStore.states)
const cities = computed(() => cityStore.cities)

const filteredStates = ref([])
const filteredCities = ref([])
const selectedState = ref(null)

const showState = ref(false)
const showCity = ref(false)
const showAddress = ref(false)

const onCountrySelect = (country) => {
  const isArgentina = country && (country.id === 7 || country.country_name === 'Argentina')
  showState.value = isArgentina
  showCity.value = false
  showAddress.value = false
  selectedState.value = null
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

const onStateSelect = (event) => {
  selectedState.value = event.value
  filteredCities.value = cities.value.filter(city => city.state_id === event.value.id)
  showCity.value = true
  emit('state-selected', event.value)
}

const onCitySelect = () => {
  showAddress.value = true
  emit('city-selected')
}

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

