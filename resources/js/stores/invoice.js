import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useInvoiceStore = defineStore('invoice', () => {
    const invoices = ref([]); // all loaded invoices
    const selectedInvoice = ref(null); // single selected invoice

    // --- Actions ---
    const setInvoices = (data) => {
        invoices.value = data.data;
    }

    const selectInvoice = (invoice) => {
        selectedInvoice.value = invoice;
    };

    const getInvoiceById = (id) => {
        if (!Array.isArray(invoices.value)) return null;
        return invoices.value.find(inv => inv.id === Number(id)) || null;
    };

    const loadInvoicesForAgency = async (agencyId) => {
        try {
            const res = await api.getInvoicesByAgency(agencyId);
            invoices.value = res.data.data;
        } catch (err) {
            console.error('Failed to load invoices', err);
        }
    };

    // --- Computed Getters ---
    const invoiceCount = computed(() => invoices.value.length);

    const selectedAgency = computed(() => selectedInvoice.value?.agency ?? null);
    const selectedPerson = computed(() => selectedInvoice.value?.plan?.user?.person ?? null);
    const selectedUser = computed(() => selectedInvoice.value?.plan?.user ?? null);

    return {
        // state
        invoices,
        selectedInvoice,

        // actions
        setInvoices,
        selectInvoice,
        getInvoiceById,
        loadInvoicesForAgency,

        // getters
        invoiceCount,
        selectedAgency,
        selectedPerson,
        selectedUser,
    };
});
