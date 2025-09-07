<template>
  <div class="row">
    <FormField v-slot="$field" name="state" class="col-12 mb-3">
      <FloatLabel variant="in">
        <Select
          v-bind="$field"
          :options="states"
          optionLabel="name"
          class="w-100"
          inputId="state_in_label"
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
import { Select, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import { useStateStore } from '@/js/stores/state'

const stateStore = useStateStore()
const states = computed(() => stateStore.states)

onMounted(async () => {
  if (!states.value.length) {
    await stateStore.loadStates()
  }
})
</script>
