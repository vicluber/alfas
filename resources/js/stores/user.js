import { defineStore } from 'pinia';
import { ref } from 'vue';

export const useUserStore = defineStore('user', () => {
    const user = ref(null);
    const userId = ref(null);
    const role = ref('');
    const isLoggedIn = ref(false);

    const firstName = ref('');
    const lastName = ref('');
    const email = ref('');
    const address = ref('');
    const postalCode = ref('');
    const cityId = ref(null);
    const stateId = ref(null);
    const cityName = ref('');
    const stateName = ref('');
    const businessId = ref(null);
    const agencyId = ref(null);

    function setUser(data) {
        user.value = data.username;
        userId.value = data.id;
        role.value = data.role;
        isLoggedIn.value = true;
        email.value = data.email
        firstName.value = data.person?.first_name || '';
        lastName.value = data.person?.last_name || '';
        address.value = data.person?.address || '';
        postalCode.value = data.person?.postal_code || '';
        cityId.value = data.person?.city_id || null;
        stateId.value = data.person?.state_id || null;
        cityName.value = data.person?.city?.name || '';
        stateName.value = data.person?.state?.name || '';
        businessId.value = data.person?.business_id || null;
        agencyId.value = data.person?.agency_id || null;
    }

    function clearUser() {
        user.value = null;
        userId.value = null;
        role.value = '';
        isLoggedIn.value = false;

        firstName.value = '';
        lastName.value = '';
        address.value = '';
        postalCode.value = '';
        cityId.value = null;
        stateId.value = null;
        cityName.value = '';
        stateName.value = '';
        businessId.value = null;
        agencyId.value = null;
    }

    return {
        user,
        userId,
        role,
        isLoggedIn,
        firstName,
        lastName,
        address,
        postalCode,
        cityId,
        stateId,
        cityName,
        stateName,
        businessId,
        agencyId,
        email,
        setUser,
        clearUser,
    };
});
