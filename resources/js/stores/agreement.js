import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useAgreementStore = defineStore('agreement', () => {
    const agreements = ref([]);

    // --- Actions ---
    const setAgreements = (data) => {
      agreements.value = data.data;
    }

    const getAgreementById = (id) => {
        if (!Array.isArray(agreements.value)) return null;
        return agreements.value.find(agr => agr.id === Number(id)) || null;
    };

    const loadAgreementsForAgency = async (agencyId) => {
        try {
            const res = await api.getAgreementsByAgency(agencyId);
            agreements.value = res.data.data;
        } catch (err) {
            console.error('Failed to load agreements', err);
        }
    };

    const loadAgreementsForBusiness = async (businessId) => {
        try {
            const res = await api.getAgreementsByBusiness(businessId);
            agreements.value = res.data.data;
        } catch (err) {
            console.error('Failed to load agreements', err);
        }
    };


    return {
        // state
        agreements,

        // actions
        setAgreements,
        getAgreementById,
        loadAgreementsForAgency,
        loadAgreementsForBusiness,
    };
});
