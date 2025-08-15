import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useCityStore = defineStore('city', () => {
    const cities = ref([]);
    const isLoaded = ref(false);
    const isLoading = ref(false);

    // --- Actions ---
    const setCities = (data) => {
        cities.value = data.data;
        isLoaded.value = true;
    };

    const getCityById = (id) => {
        if (!Array.isArray(cities.value)) return null;
        return cities.value.find(city => city.id === Number(id)) || null;
    };

    const loadCities = async (force = false) => {
        if (isLoaded.value && !force) {
            return cities.value;
        }
        
        if (isLoading.value) {
            return cities.value;
        }

        isLoading.value = true;
        try {
            const res = await api.getCities();
            cities.value = res.data.data;
            isLoaded.value = true;
            return cities.value;
        } catch (err) {
            console.error('Failed to load cities', err);
            throw err;
        } finally {
            isLoading.value = false;
        }
    };

    // --- Computed Getters ---
    const cityCount = computed(() => cities.value.length);

    return {
        cities,
        isLoaded,
        isLoading,
        setCities,
        getCityById,
        loadCities,
        cityCount,
    };
});
