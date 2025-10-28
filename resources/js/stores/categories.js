import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useCategoriesStore = defineStore('categories', () => {
  // State
  const categories = ref([]);
  const isLoaded = ref(false);
  const isLoading = ref(false);

  // Getters
  const activeCategories = computed(() => 
    categories.value.filter(category => category.is_active)
  );

  const categoriesForSelect = computed(() => 
    activeCategories.value.map(category => ({
      label: category.name,
      value: category.id
    }))
  );

  // Actions
  const loadCategories = async (force = false) => {
    if (isLoaded.value && !force) return categories.value;
    if (isLoading.value) return categories.value;
    
    isLoading.value = true;
    try {
      const response = await api.getCategories();
      categories.value = response.data.data || response.data;
      isLoaded.value = true;
      return categories.value;
    } catch (error) {
      console.error('Error loading categories:', error);
      throw error;
    } finally {
      isLoading.value = false;
    }
  };

  const loadActiveCategories = async (force = false) => {
    if (isLoaded.value && !force) return activeCategories.value;
    if (isLoading.value) return activeCategories.value;
    
    isLoading.value = true;
    try {
      const response = await api.getCategoriesActive();
      categories.value = response.data.data || response.data;
      isLoaded.value = true;
      return activeCategories.value;
    } catch (error) {
      console.error('Error loading active categories:', error);
      throw error;
    } finally {
      isLoading.value = false;
    }
  };

  const getCategoryById = (id) => {
    return categories.value.find(category => category.id === parseInt(id));
  };

  const getCategoriesByIds = (ids) => {
    if (!Array.isArray(ids)) return [];
    return categories.value.filter(category => ids.includes(category.id));
  };

  return {
    categories,
    isLoaded,
    isLoading,
    activeCategories,
    categoriesForSelect,
    loadCategories,
    loadActiveCategories,
    getCategoryById,
    getCategoriesByIds
  };
});