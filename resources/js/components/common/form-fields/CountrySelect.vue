<template>
  <div class="row">
    <FormField v-slot="$field" :name="name" class="col-12 mb-3">
      <FloatLabel variant="in">
        <AutoComplete
          v-bind="$field"
          :suggestions="filteredCountries"
          @complete="search"
          optionLabel="country_name"
          class="w-100"
          :inputId="`${name}_in_label`"
          :forceSelection="true"
          dropdown
          @item-select="onSelect"
        />
        <label :for="`${name}_in_label`">Nacionalidad</label>
      </FloatLabel>
      <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ $field?.error?.message }}
      </Message>
    </FormField>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { AutoComplete, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import { useCountryStore } from '@/js/stores/country'

const props = defineProps({
  name: { type: String, default: 'country' }
})

const emit = defineEmits(['select'])
const countryStore = useCountryStore()
const countries = computed(() => countryStore.countries)
const filteredCountries = ref([])

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredCountries.value = countries.value.filter(c =>
    c.country_name.toLowerCase().includes(query)
  )
}

const onSelect = (event) => {
  emit('select', event.value)
}
</script>
