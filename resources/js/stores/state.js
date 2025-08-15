import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useStateStore = defineStore('state', () => {
    const states = ref([]);
    const isLoaded = ref(false);
    const isLoading = ref(false);

    const setStates = (data) => {
        states.value = data.data;
        isLoaded.value = true;
    };

    const getStateById = (id) => {
        if (!Array.isArray(states.value)) return null;
        return states.value.find(state => state.id === Number(id)) || null;
    };

    const loadStates = async (force = false) => {
        if (isLoaded.value && !force) {
            return states.value;
        }
        
        if (isLoading.value) {
            return states.value;
        }

        isLoading.value = true;
        try {
            const res = await api.getStates();
            states.value = res.data.data;
            isLoaded.value = true;
            return states.value;
        } catch (err) {
            console.error('Failed to load states', err);
            throw err;
        } finally {
            isLoading.value = false;
        }
    };

    const stateCount = computed(() => states.value.length);

    return {
        states,
        isLoaded,
        isLoading,
        setStates,
        getStateById,
        loadStates,
        stateCount,
    };
});
