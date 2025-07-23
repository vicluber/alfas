import { defineStore } from 'pinia';
import { ref } from 'vue';
import api from '@/js/services/api';

export const useBusinessStore = defineStore('business', () => {
  const businesses = ref([]);

  const setBusinesses = (data) => {
    businesses.value = data.data;
  };

  const loadBusinessesForCity = async () => {
    try {
      const res = await api.getTouristBusinesses();
      businesses.value = res.data.data;
    } catch (err) {
      console.error('Failed to load businesses for city', err);
    }
  };

  return {
    businesses,
    setBusinesses,
    loadBusinessesForCity,
  };
});
