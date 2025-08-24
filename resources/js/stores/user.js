import { defineStore } from 'pinia';
import { ref } from 'vue';
import { usePeopleStore } from './people';

export const useUserStore = defineStore('user', () => {
    const user = ref(null);
    const userId = ref(null);
    const role = ref('');
    const isLoggedIn = ref(false);
    const email = ref('');

    function setUser(data) {
        user.value = data.username;
        userId.value = data.id;
        role.value = data.role;
        isLoggedIn.value = true;
        email.value = data.email;
        
        // Set person data in people store
        const peopleStore = usePeopleStore();
        peopleStore.setCurrentPerson(data.person || null);
    }

    function clearUser() {
        user.value = null;
        userId.value = null;
        role.value = '';
        isLoggedIn.value = false;
        email.value = '';
        
        // Clear person data from people store
        const peopleStore = usePeopleStore();
        peopleStore.clearCurrentPerson();
    }

    return {
        user,
        userId,
        role,
        isLoggedIn,
        email,
        setUser,
        clearUser,
    };
});
