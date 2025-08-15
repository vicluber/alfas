import { defineStore } from 'pinia';
import { ref } from 'vue';
import api from '@/js/services/api';

export const useBusinessStore = defineStore('business', () => {
  const businesses = ref([]);
  const isLoaded = ref(false);
  const isLoading = ref(false);

  const setBusinesses = (data) => {
    businesses.value = data.data;
    isLoaded.value = true;
  };

  const loadBusinessesForCity = async (force = false) => {
    if (isLoaded.value && !force) {
      return businesses.value;
    }
    
    if (isLoading.value) {
      return businesses.value;
    }

    isLoading.value = true;
    try {
      const res = await api.getTouristBusinesses();
      businesses.value = res.data.data;
      isLoaded.value = true;
      return businesses.value;
    } catch (err) {
      console.error('Failed to load businesses for city', err);
      throw err;
    } finally {
      isLoading.value = false;
    }
  };

  return {
    businesses,
    isLoaded,
    isLoading,
    setBusinesses,
    loadBusinessesForCity,
  };
});
