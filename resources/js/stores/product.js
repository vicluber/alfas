import { defineStore } from 'pinia';
import { ref } from 'vue';
import api from '@/js/services/api';

export const useProductStore = defineStore('product', () => {
  const products = ref([]);
  const isLoaded = ref(false);
  const isLoading = ref(false);
  const currentBusinessId = ref(null);

  const setProducts = (data) => {
    products.value = data.data;
    isLoaded.value = true;
  };

  const deleteProduct = async (productId) => {
    try {
      await api.deleteProduct(productId);
      products.value = products.value.filter(product => product.id !== productId);
    } catch (err) {
      console.error('Failed to delete product', err);
    }
  };

  const loadProductsForBusiness = async (businessId, force = false) => {
    if (isLoaded.value && currentBusinessId.value === businessId && !force) {
      return products.value;
    }
    
    if (isLoading.value) {
      return products.value;
    }

    isLoading.value = true;
    try {
      const res = await api.getProductsByBusiness(businessId);
      products.value = res.data.data;
      currentBusinessId.value = businessId;
      isLoaded.value = true;
      return products.value;
    } catch (err) {
      console.error('Failed to load products', err);
      throw err;
    } finally {
      isLoading.value = false;
    }
  };

  const loadProductsForCity = async (force = false) => {
    if (isLoaded.value && currentBusinessId.value === 'city' && !force) {
      return products.value;
    }
    
    if (isLoading.value) {
      return products.value;
    }

    isLoading.value = true;
    try {
      const res = await api.getClientProducts();
      products.value = res.data.data;
      currentBusinessId.value = 'city';
      isLoaded.value = true;
      return products.value;
    } catch (err) {
      console.error('Failed to load products for city', err);
      throw err;
    } finally {
      isLoading.value = false;
    }
  };

  const addProduct = (product) => {
    if (!Array.isArray(products.value)) {
      products.value = [];
    }
    products.value.push(product);
  };

  const updateProduct = (productId, updatedData) => {
    if (!Array.isArray(products.value)) return;
    
    const index = products.value.findIndex(prod => prod.id === Number(productId));
    if (index !== -1) {
      // Update the product in the store with the new data
      products.value[index] = { ...products.value[index], ...updatedData };
    }
  };

  const getProductById = (id) => {
    if (!Array.isArray(products.value)) return null;
    return products.value.find(prod => prod.id === Number(id)) || null;
  };

  return {
    products,
    isLoaded,
    isLoading,
    currentBusinessId,
    deleteProduct,
    setProducts,
    loadProductsForBusiness,
    loadProductsForCity,
    addProduct,
    updateProduct,
    getProductById,
  };
});
