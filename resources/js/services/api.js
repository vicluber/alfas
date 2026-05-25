import axios from 'axios';
import { useLoadingStore } from '@/js/stores/useLoadingStore'
import { useUserStore } from '@/js/stores/user';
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

const ADMIN_PREFIX = '/admin';
const AGENCY_PREFIX = '/agency';
const BUSINESS_PREFIX = '/business';
const HOST_PREFIX = '/host';
const CLIENT_PREFIX = '/client';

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

    requestAccountDeletion(data) {
        return apiClient.post('/user/request-account-deletion', data);
    },

    forgotPassword(email) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/forgot-password', email);
        });
    },

    resetPassword(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/reset-password', data);
        });
    },

    resendVerificationEmail(email) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/email/verification/resend', { email });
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
        return apiClient.get(`${ADMIN_PREFIX}/people`);
    },

    getProducts() {
        return apiClient.get(`${ADMIN_PREFIX}/products`);
    },

    getAlfaModules() {
        return apiClient.get('/alfa-modules'); // Available to all authenticated users
    },
    createAlfaModule(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/alfa-modules`, data);
        });
    },
    updateAlfaModule(id, data) {
        return getCsrfCookie().then(() => {
            return apiClient.put(`${ADMIN_PREFIX}/alfa-modules/${id}`, data);
        });
    },
    deleteAlfaModule(id) {
        return getCsrfCookie().then(() => {
            return apiClient.delete(`${ADMIN_PREFIX}/alfa-modules/${id}`);
        });
    },

    getNeighborhoodsByCity(cityId) {
        return apiClient.get(`/neighborhoods/city/${cityId}`);
    },

    // Alfa Zone management (admin CRUD)
    getAlfaZones() {
        return apiClient.get(`${ADMIN_PREFIX}/alfa-zones`);
    },
    createAlfaZone(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/alfa-zones`, data);
        });
    },
    updateAlfaZone(id, data) {
        return getCsrfCookie().then(() => {
            return apiClient.put(`${ADMIN_PREFIX}/alfa-zones/${id}`, data);
        });
    },
    deleteAlfaZone(id) {
        return getCsrfCookie().then(() => {
            return apiClient.delete(`${ADMIN_PREFIX}/alfa-zones/${id}`);
        });
    },

    // Category management (admin CRUD + public read)
    getCategories() {
        return apiClient.get('/categories'); // Available to all authenticated users
    },
    getCategoriesActive() {
        return apiClient.get('/categories/active'); // Available to all authenticated users
    },
    getCategoriesByModule(alfaModuleId) {
        return apiClient.get(`/categories/by-module/${alfaModuleId}`);
    },
    createCategory(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/categories`, data);
        });
    },
    updateCategory(id, data) {
        return getCsrfCookie().then(() => {
            return apiClient.put(`${ADMIN_PREFIX}/categories/${id}`, data);
        });
    },
    deleteCategory(id) {
        return getCsrfCookie().then(() => {
            return apiClient.delete(`${ADMIN_PREFIX}/categories/${id}`);
        });
    },
    
    // Revenue Distribution Rules
    getRevenueDistributionRules() {
        return apiClient.get(`${ADMIN_PREFIX}/revenue-distribution-rules`);
    },
    createRevenueDistributionRule(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/revenue-distribution-rules`, data);
        });
    },
    updateRevenueDistributionRule(id, data) {
        return getCsrfCookie().then(() => {
            return apiClient.put(`${ADMIN_PREFIX}/revenue-distribution-rules/${id}`, data);
        });
    },
    deleteRevenueDistributionRule(id) {
        return getCsrfCookie().then(() => {
            return apiClient.delete(`${ADMIN_PREFIX}/revenue-distribution-rules/${id}`);
        });
    },
    getRevenueDistributionRuleOptions() {
        return apiClient.get(`${ADMIN_PREFIX}/revenue-distribution-rules-options`);
    },

    // Revenue Distributions (admin read-only)
    getRevenueDistributions() {
        return apiClient.get(`${ADMIN_PREFIX}/revenue-distributions`);
    },
    // COMMENTED OUT: Feature may not be needed anymore
    // getModuleAssignments() {
    //     return apiClient.get(`${ADMIN_PREFIX}/module-assignments`);
    // },
    // createModuleAssignment(data) {
    //     return apiClient.post(`${ADMIN_PREFIX}/module-assignments`, data);
    // },
    // deleteModuleAssignment(id) {
    //     return apiClient.delete(`${ADMIN_PREFIX}/module-assignments/${id}`);
    // },

    getUsers() {
        return apiClient.get(`${ADMIN_PREFIX}/users`);
    },

    createUser(userData) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/users`, userData);
        });
    },

    createPerson(personData) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/people`, personData);
        });
    },

    getCities() {
        return apiClient.get('/cities');
    },
    getNeighborhoods() {
        return apiClient.get('/neighborhoods');
    },

    getStates() {
        return apiClient.get('/states');
    },

    // Agency user role endpoints
    createPlanSale(saleForm) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${AGENCY_PREFIX}/createSale`, saleForm);
        });
    },

    createProduct(productData){
      return getCsrfCookie().then( () => {
        return apiClient.post(`${BUSINESS_PREFIX}/products`, productData);
      });
    },

    updateProduct(productId, productData){
      console.log()
      return getCsrfCookie().then( () => {
        return apiClient.put(`${BUSINESS_PREFIX}/products/${productId}`, productData);
      });
    },

    deleteProduct(productId) {
        return apiClient.delete(`${BUSINESS_PREFIX}/products/${productId}`);
    },

    updateBusinessLogo(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${BUSINESS_PREFIX}/logo`, data);
        });
    },

    // MercadoPago OAuth
    getMercadoPagoAuthUrl() {
        return apiClient.get(`${BUSINESS_PREFIX}/mercadopago/auth-url`);
    },

    getMercadoPagoStatus() {
        return apiClient.get(`${BUSINESS_PREFIX}/mercadopago/status`);
    },

    disconnectMercadoPago() {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${BUSINESS_PREFIX}/mercadopago/disconnect`);
        });
    },

    getProductsByBusiness() {
        return apiClient.get(`${BUSINESS_PREFIX}/products`);
    },

    getClientProducts() {
        return apiClient.get(`${CLIENT_PREFIX}/products`);
    },

    getClientProductsByBusiness(businessId) {
        return apiClient.get(`${CLIENT_PREFIX}/business/${businessId}/products`);
    },

    getClientBusinesses() {
        return apiClient.get(`${CLIENT_PREFIX}/businesses`);
    },

    createMercadoPagoPurchase(purchaseData) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${CLIENT_PREFIX}/purchases/mercadopago`, purchaseData);
        });
    },

    getMyMarketplacePurchases() {
        return apiClient.get(`${CLIENT_PREFIX}/purchases/marketplace`);
    },

    markPurchaseAsUsed(productId) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${CLIENT_PREFIX}/purchases/use`, { product_id: productId });
        });
    },

    publishMarketProduct(productId) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${CLIENT_PREFIX}/market-products`, { product_id: productId });
        });
    },

    getMarketProducts() {
        return apiClient.get('/market-products');
    },

    getMarketplacePrice(marketProductId, quantity = 1) {
        return apiClient.get('/market-products/price', {
            params: {
                market_product_id: marketProductId,
                quantity: quantity
            }
        });
    },

    createAgreement(agreementData) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${AGENCY_PREFIX}/createAgreement`, agreementData);
        });
    },

    getInvoices() {
        return apiClient.get(`${AGENCY_PREFIX}/invoices`);
    },

    getAgencyRevenueDistributions() {
        return apiClient.get(`${AGENCY_PREFIX}/revenue-distributions`);
    },

    getHostInvoices() {
        return apiClient.get(`${HOST_PREFIX}/invoices`);
    },

    getHostRevenueDistributions() {
        return apiClient.get(`${HOST_PREFIX}/revenue-distributions`);
    },

    getAgreementsByAgency(agencyId) {
        return apiClient.get(`${AGENCY_PREFIX}/agreements/${agencyId}`);
    },

    getAgreementsByBusiness(businessId) {
        return apiClient.get(`${HOST_PREFIX}/agreements/business/${businessId}`);
    },

    getSaleById(saleId) {
        return apiClient.get(`${AGENCY_PREFIX}/sale/${saleId}`);
    },
    
    getPerson(personId) {
      return apiClient.get(`${ADMIN_PREFIX}/people/${personId}`);
    },

    getAllPeopleCredits() {
      return apiClient.get(`${ADMIN_PREFIX}/credits/all-people`);
    },

    getWithdrawalRequestDetails(personId) {
      return apiClient.get(`${ADMIN_PREFIX}/credits/withdrawal-request/${personId}`);
    },

    getPersonCredits(personId) {
      return apiClient.get(`${ADMIN_PREFIX}/people/${personId}/credits`);
    },

    transferPersonCredits(personId, mpAlias) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/people/${personId}/credits/transfer`, {
                mp_alias: mpAlias
            });
        });
    },

    markWithdrawalAsTransferred(personId, transferReference) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/credits/mark-transferred/${personId}`, {
                transfer_reference: transferReference,
            });
        });
    },

    editPerson(personId, personData) {
        return apiClient.put(`${ADMIN_PREFIX}/people/${personId}`, personData);
    },

    updateUser(userId, userData) {
        return apiClient.put(`${ADMIN_PREFIX}/users/${userId}`, userData);
    },

    updateBusiness(businessId, businessData) {
        return apiClient.put(`${ADMIN_PREFIX}/businesses/${businessId}`, businessData);
    },

    updateAgency(agencyId, agencyData) {
        return apiClient.put(`${ADMIN_PREFIX}/agencies/${agencyId}`, agencyData);
    },

    deletePerson(personId) {
        return apiClient.delete(`${ADMIN_PREFIX}/people/${personId}`);
    },

    createPlan(planData) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${HOST_PREFIX}/plans`, planData);
        });
    },

    acceptPlanInvitation(data) {
        return apiClient.post('/plans/accept', data);
    },
    checkPlanInvitation(params) {
        return apiClient.get('/plans/invitation-check', { params });
    },
    acceptPlanInvitationExisting(data) {
        return apiClient.post('/plans/accept-existing', data);
    },

    sendInvitation(invitationData) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/invitations`, invitationData);
        });
    },

    sendExternalUserInvitation(invitationData) {
        return getCsrfCookie().then(() => {
            return apiClient.post(`${ADMIN_PREFIX}/invitations/external-user`, invitationData);
        });
    },

    submitBusinessProof(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/external/submit-business-proof', data);
        });
    },

    acceptInvitation(data) {
        return apiClient.post('/invitations/accept', data);
    },

    checkAgreementInvitation(params) {
        return apiClient.get('/agreements/check', { params });
    },
    acceptAgreementInvitationExisting(data) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/agreements/accept-existing', data);
        });
    },
    acceptAgreementInvitation(data) {
        return apiClient.post('/agreements/accept', data);
    },

    createMercadoPagoPlanPayment(planData) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/plans/mercadopago', planData);
        });
    },

    checkPlanStatus(email) {
        return getCsrfCookie().then(() => {
            return apiClient.post('/plans/check-status', { email });
        });
    },

    getPlanPricing() {
        return apiClient.get('/plans/pricing');
    },

    getBusinessLocationsByModule(alfaModuleId) {
        const params = alfaModuleId ? { alfa_module_id: alfaModuleId } : {};
        return apiClient.get('/businesses/locations', { params });
    },

    // Credit management endpoints (work for agency, business, and host roles)
    getCredits() {
        const userStore = useUserStore();
        const userRole = userStore.role;

        let prefix;
        if (userRole === 'agency_user') {
            prefix = AGENCY_PREFIX;
        } else if (userRole === 'business_user') {
            prefix = BUSINESS_PREFIX;
        } else if (userRole === 'host_user') {
            prefix = HOST_PREFIX;
        } else {
            throw new Error('Credit management not available for this user role');
        }

        return apiClient.get(`${prefix}/credits`);
    },

    getCreditHistory() {
        const userStore = useUserStore();
        const userRole = userStore.role;

        let prefix;
        if (userRole === 'agency_user') {
            prefix = AGENCY_PREFIX;
        } else if (userRole === 'business_user') {
            prefix = BUSINESS_PREFIX;
        } else if (userRole === 'host_user') {
            prefix = HOST_PREFIX;
        } else {
            throw new Error('Credit management not available for this user role');
        }

        return apiClient.get(`${prefix}/credits/history`);
    },

    canCashOut() {
        const userStore = useUserStore();
        const userRole = userStore.role;

        let prefix;
        if (userRole === 'agency_user') {
            prefix = AGENCY_PREFIX;
        } else if (userRole === 'business_user') {
            prefix = BUSINESS_PREFIX;
        } else if (userRole === 'host_user') {
            prefix = HOST_PREFIX;
        } else {
            throw new Error('Credit management not available for this user role');
        }

        return apiClient.get(`${prefix}/credits/can-cash-out`);
    },

    previewCashOut(amount) {
        const userStore = useUserStore();
        const userRole = userStore.role;

        let prefix;
        if (userRole === 'agency_user') {
            prefix = AGENCY_PREFIX;
        } else if (userRole === 'business_user') {
            prefix = BUSINESS_PREFIX;
        } else if (userRole === 'host_user') {
            prefix = HOST_PREFIX;
        } else {
            throw new Error('Credit management not available for this user role');
        }

        return getCsrfCookie().then(() => {
            return apiClient.post(`${prefix}/credits/preview-cash-out`, { amount });
        });
    },

    processCashOut(amount) {
        const userStore = useUserStore();
        const userRole = userStore.role;

        let prefix;
        if (userRole === 'agency_user') {
            prefix = AGENCY_PREFIX;
        } else if (userRole === 'business_user') {
            prefix = BUSINESS_PREFIX;
        } else if (userRole === 'host_user') {
            prefix = HOST_PREFIX;
        } else {
            throw new Error('Credit management not available for this user role');
        }

        return getCsrfCookie().then(() => {
            return apiClient.post(`${prefix}/credits/cash-out`, { amount });
        });
    },

    requestCreditWithdrawal() {
        const userStore = useUserStore();
        const userRole = userStore.role;

        let prefix;
        if (userRole === 'agency_user') {
            prefix = AGENCY_PREFIX;
        } else if (userRole === 'business_user') {
            prefix = BUSINESS_PREFIX;
        } else if (userRole === 'host_user') {
            prefix = HOST_PREFIX;
        } else {
            throw new Error('Credit management not available for this user role');
        }

        return getCsrfCookie().then(() => {
            return apiClient.post(`${prefix}/credits/request-withdrawal`);
        });
    },

    // User profile management
    updatePersonMpAlias(data) {
        return getCsrfCookie().then(() => {
            return apiClient.put('/user/mp-alias', data);
        });
    }
};
