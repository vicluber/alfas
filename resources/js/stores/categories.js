import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import api from '@/js/services/api';

export const useCategoriesStore = defineStore('categories', () => {
  // State
  const categories = ref([]);
  const categoriesByModule = ref({});
  const isLoaded = ref(false);
  const isLoading = ref(false);
  const isLoadedByModule = ref({});
  const isLoadingByModule = ref({});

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

  const categoriesGroupedByModule = computed(() => {
    // Group categories by alfa_module
    const grouped = {};
    activeCategories.value.forEach(category => {
      const moduleName = category.alfa_module?.name || 'Sin módulo';
      if (!grouped[moduleName]) {
        grouped[moduleName] = [];
      }
      grouped[moduleName].push({
        label: category.name,
        value: category.id
      });
    });

    // Convert to array format for PrimeVue optgroup
    return Object.entries(grouped).map(([moduleName, items]) => ({
      label: moduleName,
      code: moduleName.toLowerCase().replace(/\s+/g, '-'),
      items: items
    }));
  });

  const getActiveCategoriesByModule = (alfaModuleId) => {
    const key = String(alfaModuleId ?? '');
    if (!key) return [];
    return categoriesByModule.value[key] || [];
  };

  const categoriesForSelectByModule = (alfaModuleId) => (
    getActiveCategoriesByModule(alfaModuleId).map(category => ({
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

  const loadActiveCategoriesByModule = async (alfaModuleId, force = false) => {
    if (!alfaModuleId) return [];
    const key = String(alfaModuleId);
    if (isLoadedByModule.value[key] && !force) {
      return categoriesByModule.value[key] || [];
    }
    if (isLoadingByModule.value[key]) {
      return categoriesByModule.value[key] || [];
    }

    isLoadingByModule.value = { ...isLoadingByModule.value, [key]: true };
    try {
      const response = await api.getCategoriesByModule(alfaModuleId);
      const list = response.data.data || response.data;
      categoriesByModule.value = { ...categoriesByModule.value, [key]: list };
      isLoadedByModule.value = { ...isLoadedByModule.value, [key]: true };
      return list;
    } catch (error) {
      console.error('Error loading categories by module:', error);
      throw error;
    } finally {
      isLoadingByModule.value = { ...isLoadingByModule.value, [key]: false };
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
    categoriesByModule,
    isLoaded,
    isLoading,
    isLoadedByModule,
    isLoadingByModule,
    activeCategories,
    categoriesForSelect,
    categoriesGroupedByModule,
    categoriesForSelectByModule,
    loadCategories,
    loadActiveCategories,
    loadActiveCategoriesByModule,
    getCategoryById,
    getCategoriesByIds
  };
});
