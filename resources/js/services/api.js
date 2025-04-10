import axios from 'axios';

const API_BASE_URL = 'https://alphas.ddev.site';

// Axios instance
const apiClient = axios.create({
    baseURL: `${API_BASE_URL}/api`,
    withCredentials: true,
    headers: {
        'Content-Type': 'application/json'
    }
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
        return apiClient.post('/logout');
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

    // Agent user role enpoints
    getAgencies() {
        return apiClient.get('/agencies');
    },
    getInvoicesByAgency(agencyId) {
        return apiClient.get(`/invoices/agency/${agencyId}`);
    }    
};
