import { defineStore } from 'pinia'
import { ref } from 'vue'
import api from '@/js/services/api'

export const useRevenueDistributionStore = defineStore('revenueDistribution', () => {
  const distributions = ref([])
  const isLoaded = ref(false)
  const isLoading = ref(false)

  const loadDistributions = async (force = false) => {
    if (isLoaded.value && !force) return distributions.value
    if (isLoading.value) return distributions.value

    isLoading.value = true
    try {
      const response = await api.getAgencyRevenueDistributions()
      distributions.value = response.data.data
      isLoaded.value = true
      return distributions.value
    } finally {
      isLoading.value = false
    }
  }

  return { distributions, isLoaded, isLoading, loadDistributions }
})
