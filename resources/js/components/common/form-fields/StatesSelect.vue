<template>
  <div class="row">
    <FormField v-slot="$field" name="state" class="col-12 mb-3">
      <FloatLabel variant="in">
        <AutoComplete
          v-bind="$field"
          :suggestions="filteredStates"
          @complete="search"
          optionLabel="name"
          class="w-100"
          inputId="state_in_label"
          :forceSelection="true"
          dropdown
        />
        <label for="state_in_label">Provincia</label>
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
import { useStateStore } from '@/js/stores/state'

const stateStore = useStateStore()
const states = computed(() => stateStore.states)
const filteredStates = ref([])

const search = (event) => {
  const query = event.query.toLowerCase()
  filteredStates.value = states.value.filter(state =>
    state.name.toLowerCase().includes(query)
  )
}

onMounted(async () => {
  if (!states.value.length) {
    await stateStore.loadStates()
  }
})
</script>
