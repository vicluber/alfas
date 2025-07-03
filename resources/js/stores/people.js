import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const usePeopleStore = defineStore('people', () => {
  const people = ref([]);

  const setPeople = (data) => {
    people.value = Array.isArray(data.data) ? data.data : [];
  };

  const loadPeople = async () => {
    try {
      const res = await api.getPeople();
      people.value = Array.isArray(res.data.data) ? res.data.data : [];
    } catch (err) {
      console.error('Failed to load people', err);
    }
  };

  const getPersonById = (id) => {
    if (!Array.isArray(people.value)) return null;
    return people.value.find(person => person.id === Number(id)) || null;
  };

  const peopleCount = computed(() => Array.isArray(people.value) ? people.value.length : 0);

  return {
    people,
    setPeople,
    loadPeople,
    getPersonById,
    peopleCount,
  };
});
