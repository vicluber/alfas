import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useUsersStore = defineStore('users', () => {
  const users = ref([]);

  const setUsers = (data) => {
    users.value = Array.isArray(data.data) ? data.data : [];
  };

  const loadUsers = async () => {
    try {
      const res = await api.getUsers();
      users.value = Array.isArray(res.data.data) ? res.data.data : [];
    } catch (err) {
      console.error('Failed to load users', err);
    }
  };

  const getUserById = (id) => {
    if (!Array.isArray(users.value)) return null;
    return users.value.find(user => user.id === Number(id)) || null;
  };

  const usersCount = computed(() => Array.isArray(users.value) ? users.value.length : 0);

  return {
    users,
    setUsers,
    loadUsers,
    getUserById,
    usersCount,
  };
});
