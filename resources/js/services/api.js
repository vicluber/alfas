import axios from 'axios';
import { useLoadingStore } from '@/js/stores/useLoadingStore'
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL;

const apiClient = axios.create({
    baseURL: `${API_BASE_URL}/api`,
    withCredentials: true,
    headers: {
        'Content-Type': 'application/json'
    }
});

apiClient.interceptors.request.use(config => {
  const store = useLoadingStore();
  store.start();
  return config;
}, error => {
  const store = useLoadingStore();
  store.stop();
  return Promise.reject(error);
});

apiClient.interceptors.response.use(response => {
  const store = useLoadingStore();
  store.stop();
  return response;
}, error => {
  const store = useLoadingStore();
  store.stop();
  return Promise.reject(error);
});

// CSRF protection (debe llamarse antes del login o cualquier POST)
const getCsrfCookie = () => {
    return axios.get(`${API_BASE_URL}/sanctum/csrf-cookie`, {
        withCredentials: true
    });
};

export default {
    // Auth
    async login(credentials) {
        await getCsrfCookie();
        return apiClient.post('/login', credentials);
    },

    logout() {
        return getCsrfCookie().then(() => {
            return apiClient.post('/logout');
        });
    },

    register(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/register', data);
        });
    },

    // Admin endpoints
    getUser() {
        return apiClient.get('/user');
    },

    checkSession() {
        return apiClient.get('/session-check');
    },

    getPeople() {
        return apiClient.get('/people');
    },

    getProducts() {
        return apiClient.get('/products');
    },

    getBusinesses() {
        return apiClient.get('/businesses');
    },

    getAgencies() {
        return apiClient.get('/agencies');
    },

    createAgency(agencyData) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/agencies', agencyData);
        });
    },

    getCities() {
        return apiClient.get('/cities');
    },

    getStates() {
        return apiClient.get('/states');
    },

    // Agency user role endpoints
    createPlanSale(saleForm) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/agency/createSale', saleForm);
        });
    },

    createProduct(productData){
      return getCsrfCookie().then( () => {
        return apiClient.post('/business/createProduct', productData);
      });
    },

    createAgreement(agreementData) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/agency/createAgreement', agreementData);
        });
    },

    getInvoicesByAgency(agencyId) {
        return apiClient.get(`/invoices/agency/${agencyId}`);
    },

    getAgreementsByAgency(agencyId) {
        return apiClient.get(`/agreements/agency/${agencyId}`);
    },

    getAgreementsByBusiness(businessId) {
        return apiClient.get(`/agreements/business/${businessId}`);
    },

    getSaleById(saleId) {
        return apiClient.get(`/sale/${saleId}`);
    },
    
    getPerson(personId) {
      return apiClient.get(`/people/${personId}`);
    },

    editPerson(personId, personData) {
        return apiClient.put(`/people/${personId}`, personData);
    },

    createPlan(planData) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/plans', planData);
        });
    }
};
