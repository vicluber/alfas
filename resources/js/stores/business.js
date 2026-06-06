import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useBusinessStore = defineStore('business', () => {
  const businesses = ref([]);
  const currentBusiness = ref(null); // Current user's business data
  const isLoaded = ref(false);
  const isLoading = ref(false);
  const planScheduled = ref(false);
  const planStartsAt = ref(null);

  const setBusinesses = (data) => {
    businesses.value = data.data;
    isLoaded.value = true;
  };

  const setCurrentBusiness = (businessData) => {
    currentBusiness.value = businessData;
  };

  const clearCurrentBusiness = () => {
    currentBusiness.value = null;
  };

  const loadBusinessesForCity = async (force = false) => {
    if (isLoaded.value && !force) {
      return businesses.value;
    }

    if (isLoading.value) {
      return businesses.value;
    }

    isLoading.value = true;
    try {
      const res = await api.getClientBusinesses();
      businesses.value = res.data.data;
      planScheduled.value = res.data.plan_scheduled || false;
      planStartsAt.value = res.data.plan_starts_at || null;
      isLoaded.value = true;
      return businesses.value;
    } catch (err) {
      console.error('Failed to load businesses for city', err);
      throw err;
    } finally {
      isLoading.value = false;
    }
  };

  // Computed properties for current business data
  const businessName = computed(() => currentBusiness.value?.name || '');
  const businessCompanyEmail = computed(() => currentBusiness.value?.company_email || '');
  const businessAddress = computed(() => currentBusiness.value?.address || '');
  const businessPostalCode = computed(() => currentBusiness.value?.postal_code || '');
  const businessCityId = computed(() => currentBusiness.value?.city_id || null);
  const businessStateId = computed(() => currentBusiness.value?.state_id || null);
  const businessRole = computed(() => currentBusiness.value?.role || '');
  const businessTaxNumber = computed(() => currentBusiness.value?.tax_number || '');
  const businessLogoId = computed(() => currentBusiness.value?.logo_id || null);
  const businessLogo = computed(() => currentBusiness.value?.logo || null);
  const businessLogoPath = computed(() => currentBusiness.value?.logo?.file_path || null);
  const businessLogoUrl = computed(() => currentBusiness.value?.logo?.full_url ?? null);
  const businessCityName = computed(() => currentBusiness.value?.city?.name || '');
  const businessStateName = computed(() => currentBusiness.value?.state?.name || '');
  const businessAlfaModule = computed(() => currentBusiness.value?.alfa_module || null);
  const businessMinimumDiscountThreshold = computed(() => Number(currentBusiness.value?.alfa_module?.minimum_discount_threshold) || 20000);

  return {
    // Arrays and bulk data
    businesses,
    isLoaded,
    isLoading,
    planScheduled,
    planStartsAt,

    // Current user's business data
    currentBusiness,
    businessName,
    businessCompanyEmail,
    businessAddress,
    businessPostalCode,
    businessCityId,
    businessStateId,
    businessRole,
    businessTaxNumber,
    businessLogoId,
    businessLogo,
    businessLogoPath,
    businessLogoUrl,
    businessCityName,
    businessStateName,
    businessAlfaModule,
    businessMinimumDiscountThreshold,

    // Actions
    setBusinesses,
    setCurrentBusiness,
    clearCurrentBusiness,
    loadBusinessesForCity,
  };
});
