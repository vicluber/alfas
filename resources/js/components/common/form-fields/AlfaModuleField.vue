<template>
  <div class="row">
    <FormField v-slot="$field" name="alfa_module" class="col-12 mb-3">
      <FloatLabel variant="in">
        <Select
          v-bind="$field"
          :options="alfaModules"
          optionLabel="name"
          optionValue="id"
          class="w-100"
          inputId="alfa_module_in_label"
          placeholder="Selecciona un módulo"
          :loading="isLoading"
        />
        <label for="alfa_module_in_label">Módulo Alfa</label>
      </FloatLabel>
      <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ $field?.error?.message }}
      </Message>
    </FormField>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { Select, FloatLabel, Message } from 'primevue'
import { FormField } from '@primevue/forms'
import api from '@/js/services/api'

const alfaModules = ref([])
const isLoading = ref(false)

const loadAlfaModules = async () => {
  isLoading.value = true
  try {
    const response = await api.getAlfaModules()
    // Handle Laravel resource collection structure
    const data = response.data.data || response.data
    alfaModules.value = Array.isArray(data) ? data : []
  } catch (error) {
    console.error('Error loading alfa modules:', error)
    alfaModules.value = [] // Fallback to empty array
  } finally {
    isLoading.value = false
  }
}

onMounted(() => {
  loadAlfaModules()
})
</script>