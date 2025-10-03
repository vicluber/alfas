import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '../services/api';

export const useDestinationStore = defineStore('destination', () => {
    // Hierarchical data
    const states = ref([]);
    const cities = ref([]);
    const neighborhoods = ref([]);
    
    const isLoaded = ref(false);
    const isLoading = ref(false);

    // Computed properties for filtering
    const citiesByState = computed(() => (stateId) => 
        cities.value.filter(city => city.state_id === stateId)
    );

    const neighborhoodsByCity = computed(() => (cityId) => 
        neighborhoods.value.filter(neighborhood => neighborhood.city_id === cityId)
    );

    // Legacy computed for backward compatibility (returns cities)
    const destinations = computed(() => cities.value);
    const destinationCount = computed(() => cities.value.length);

    const getDestinationById = (id) => {
        return cities.value.find(d => d.id === id) || null;
    };

    const getStateById = (id) => {
        return states.value.find(s => s.id === id) || null;
    };

    const getCityById = (id) => {
        return cities.value.find(c => c.id === id) || null;
    };

    const getNeighborhoodById = (id) => {
        return neighborhoods.value.find(n => n.id === id) || null;
    };

    const loadDestinations = async (alfaModuleId, force = false) => {
        if (isLoaded.value && !force) return { states: states.value, cities: cities.value, neighborhoods: neighborhoods.value };
        if (isLoading.value) return { states: states.value, cities: cities.value, neighborhoods: neighborhoods.value };
        
        isLoading.value = true;
        try {
            const response = await api.getBusinessLocationsByModule(alfaModuleId);
            states.value = response.data.states || [];
            cities.value = response.data.cities || [];
            neighborhoods.value = response.data.neighborhoods || [];
            isLoaded.value = true;
            return { states: states.value, cities: cities.value, neighborhoods: neighborhoods.value };
        } catch (error) {
            console.error('Error loading destinations:', error);
            // Fallback to empty arrays
            states.value = [];
            cities.value = [];
            neighborhoods.value = [];
            throw error;
        } finally {
            isLoading.value = false;
        }
    };

    const clearDestinations = () => {
        states.value = [];
        cities.value = [];
        neighborhoods.value = [];
        isLoaded.value = false;
        isLoading.value = false;
    };

    return {
        // Hierarchical data
        states,
        cities,
        neighborhoods,
        
        // Computed filters
        citiesByState,
        neighborhoodsByCity,
        
        // Legacy compatibility
        destinations,
        destinationCount,
        
        // State management
        isLoaded,
        isLoading,
        
        // Methods
        getDestinationById,
        getStateById,
        getCityById,
        getNeighborhoodById,
        loadDestinations,
        clearDestinations,
    };
});
