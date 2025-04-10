import { defineStore } from 'pinia';
import { ref } from 'vue';

export const useUserStore = defineStore('user', () => {
    const user = ref(null);
    const role = ref('');
    const isLoggedIn = ref(false);

    function setUser(data) {
        user.value = data;
        role.value = data.role;
        isLoggedIn.value = true;
    }

    function clearUser() {
        user.value = null;
        role.value = '';
        isLoggedIn.value = false;
    }

    return {
        user,
        role,
        isLoggedIn,
        setUser,
        clearUser,
    };
});
