import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useAgencyStore = defineStore('agency', () => {
  const agencies = ref([]);

  const setAgencies = (data) => {
    agencies.value = Array.isArray(data.data) ? data.data : [];
  };

  const getAgencyById = (id) => {
    if (!Array.isArray(agencies.value)) return null;
    return agencies.value.find(agency => agency.id === Number(id)) || null;
  };

  const loadAgencies = async () => {
    try {
      const res = await api.getAgencies();
      agencies.value = Array.isArray(res.data.data) ? res.data.data : [];
    } catch (err) {
      console.error('Failed to load agencies', err);
    }
  };

  const agencyCount = computed(() => Array.isArray(agencies.value) ? agencies.value.length : 0);

  return {
    agencies,
    setAgencies,
    getAgencyById,
    loadAgencies,
    agencyCount,
  };
});
