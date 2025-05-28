import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useCityStore = defineStore('city', () => {
    const cities = ref([]);

    // --- Actions ---
    const setCities = (data) => {
        cities.value = data.data;
    };

    const getCityById = (id) => {
        if (!Array.isArray(cities.value)) return null;
        return cities.value.find(city => city.id === Number(id)) || null;
    };

    const loadCities = async () => {
        try {
            const res = await api.getCities();
            console.log(cities)
            cities.value = res.data.data;
        } catch (err) {
            console.error('Failed to load cities', err);
        }
    };

    // --- Computed Getters ---
    const cityCount = computed(() => cities.value.length);

    return {
        cities,
        setCities,
        getCityById,
        loadCities,
        cityCount,
    };
});