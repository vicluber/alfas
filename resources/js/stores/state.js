import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useStateStore = defineStore('state', () => {
    const states = ref([]);

    const setStates = (data) => {
        states.value = data.data;
    };

    const getStateById = (id) => {
        if (!Array.isArray(states.value)) return null;
        return states.value.find(state => state.id === Number(id)) || null;
    };

    const loadStates = async () => {
        try {
            const res = await api.getStates();
            states.value = res.data.data;
        } catch (err) {
            console.error('Failed to load states', err);
        }
    };

    const stateCount = computed(() => states.value.length);

    return {
        states,
        setStates,
        getStateById,
        loadStates,
        stateCount,
    };
});
