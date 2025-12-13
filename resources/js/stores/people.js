import { defineStore } from 'pinia';
import { ref, computed, watch } from 'vue';
import api from '@/js/services/api';

export const usePeopleStore = defineStore('people', () => {
  const people = ref([]);
  const currentPerson = ref(null); // Current user's person data
  const isLoaded = ref(false);
  const isLoading = ref(false);

  const setPeople = (data) => {
    people.value = Array.isArray(data.data) ? data.data : [];
  };

  const setCurrentPerson = (personData) => {
    currentPerson.value = personData;
  };

  const clearCurrentPerson = () => {
    currentPerson.value = null;
  };

  const loadPeople = async (force = false) => {
    if (isLoaded.value && !force) return people.value;
    if (isLoading.value) return people.value;
    
    isLoading.value = true;
    try {
      const res = await api.getPeople();
      people.value = Array.isArray(res.data.data) ? res.data.data : [];
      isLoaded.value = true;
      return people.value;
    } catch (err) {
      console.error('Failed to load people', err);
      throw err;
    } finally {
      isLoading.value = false;
    }
  };

  const getPersonById = (id) => {
    if (!Array.isArray(people.value)) return null;
    return people.value.find(person => person.id === Number(id)) || null;
  };

  // Computed properties for current person data
  const firstName = computed(() => currentPerson.value?.first_name || '');
  const lastName = computed(() => currentPerson.value?.last_name || '');
  const mpAlias = ref(currentPerson.value?.mp_alias || '');
  const address = computed(() => currentPerson.value?.address || '');
  const postalCode = computed(() => currentPerson.value?.postal_code || '');
  const cityId = computed(() => currentPerson.value?.city_id || null);
  const stateId = computed(() => currentPerson.value?.state_id || null);
  const cityName = computed(() => currentPerson.value?.city?.name || '');
  const stateName = computed(() => currentPerson.value?.state?.name || '');
  const businessId = computed(() => currentPerson.value?.business_id || null);
  const agencyId = computed(() => currentPerson.value?.agency_id || null);

  const peopleCount = computed(() => Array.isArray(people.value) ? people.value.length : 0);

  // Watch currentPerson to update mpAlias when person data changes
  watch(currentPerson, (newPerson) => {
    if (newPerson) {
      mpAlias.value = newPerson.mp_alias || '';
    }
  });

  return {
    // Arrays and bulk data
    people,
    isLoaded,
    isLoading,

    // Current user's person data
    currentPerson,
    firstName,
    lastName,
    mpAlias,
    address,
    postalCode,
    cityId,
    stateId,
    cityName,
    stateName,
    businessId,
    agencyId,

    // Actions
    setPeople,
    setCurrentPerson,
    clearCurrentPerson,
    loadPeople,
    getPersonById,

    // Computed
    peopleCount,
  };
});
