import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useInvoiceStore = defineStore('invoice', () => {
    const invoices = ref([]); // all loaded invoices
    const selectedInvoice = ref(null); // single selected invoice
    const agreements = ref([]);

    // --- Actions ---
    const setInvoices = (data) => {
        invoices.value = data.data;
    }

    const setAgreements = (data) => {
      agreements.value = data.data;
    }

    const selectInvoice = (invoice) => {
        selectedInvoice.value = invoice;
    };

    const getInvoiceById = (id) => {
        if (!Array.isArray(invoices.value)) return null;
        return invoices.value.find(inv => inv.id === Number(id)) || null;
    };

    const getAgreementById = (id) => {
        if (!Array.isArray(agreements.value)) return null;
        return agreements.value.find(agr => agr.id === Number(id)) || null;
    };

    const loadInvoicesForAgency = async (agencyId) => {
        try {
            const res = await api.getInvoicesByAgency(agencyId);
            invoices.value = res.data.data;
        } catch (err) {
            console.error('Failed to load invoices', err);
        }
    };

    const loadAgreementsForAgency = async (agencyId) => {
        try {
            const res = await api.getAgreementsByAgency(agencyId);
            agreements.value = res.data.data;
            console.log(agreements.value)
        } catch (err) {
            console.error('Failed to load agreements', err);
        }
    };

    // --- Computed Getters ---
    const invoiceCount = computed(() => invoices.value.length);

    const selectedAgency = computed(() => selectedInvoice.value?.agency ?? null);
    const selectedPerson = computed(() => selectedInvoice.value?.person ?? null);
    const selectedUser = computed(() => selectedInvoice.value?.person?.user ?? null);

    return {
        // state
        invoices,
        agreements,
        selectedInvoice,

        // actions
        setInvoices,
        setAgreements,
        selectInvoice,
        getInvoiceById,
        getAgreementById,
        loadInvoicesForAgency,
        loadAgreementsForAgency,

        // getters
        invoiceCount,
        selectedAgency,
        selectedPerson,
        selectedUser,
    };
});
