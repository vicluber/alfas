import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useNeighborhoodStore = defineStore('neighborhood', () => {
    const neighborhoods = ref([]);
    const isLoaded = ref(false);
    const isLoading = ref(false);

    // --- Actions ---
    const setNeighborhoods = (data) => {
        neighborhoods.value = data.data;
        isLoaded.value = true;
    };

    const getNeighborhoodById = (id) => {
        if (!Array.isArray(neighborhoods.value)) return null;
        return neighborhoods.value.find(neighborhood => neighborhood.id === Number(id)) || null;
    };

    const loadNeighborhoods = async (force = false) => {
        if (isLoaded.value && !force) {
            return neighborhoods.value;
        }
        
        if (isLoading.value) {
            return neighborhoods.value;
        }

        isLoading.value = true;
        try {
            const res = await api.getNeighborhoods();
            neighborhoods.value = res.data.data || res.data;
            isLoaded.value = true;
            return neighborhoods.value;
        } catch (err) {
            console.error('Failed to load neighborhoods', err);
            throw err;
        } finally {
            isLoading.value = false;
        }
    };

    // --- Computed Getters ---
    const neighborhoodCount = computed(() => neighborhoods.value.length);
    
    const neighborhoodsByCity = computed(() => (cityId) => 
        neighborhoods.value.filter(neighborhood => neighborhood.city_id === cityId)
    );

    return {
        neighborhoods,
        isLoaded,
        isLoading,
        setNeighborhoods,
        getNeighborhoodById,
        loadNeighborhoods,
        neighborhoodCount,
        neighborhoodsByCity,
    };
});