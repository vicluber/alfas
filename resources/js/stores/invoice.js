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

    const loadInvoices = async () => {
        try {
            const res = await api.getInvoices();
            invoices.value = res.data.data;
        } catch (err) {
            console.error('Failed to load invoices', err);
        }
    };

    const addInvoice = (invoice) => {
        if (!Array.isArray(invoices.value)) {
            invoices.value = [];
        }
        invoices.value.push(invoice);
    };

    // --- Computed Getters ---
    const invoiceCount = computed(() => invoices.value.length);

    const selectedPlan = computed(() => selectedInvoice.value?.plan ?? null);
    const selectedPerson = computed(() => selectedPlan.value?.user?.person ?? null);
    const selectedUser = computed(() => selectedPlan.value?.user ?? null);

    return {
        // state
        invoices,
        selectedInvoice,

        // actions
        setInvoices,
        selectInvoice,
        getInvoiceById,
        loadInvoices,
        addInvoice,

        // getters
        invoiceCount,
        selectedPlan,
        selectedPerson,
        selectedUser,
    };
});
