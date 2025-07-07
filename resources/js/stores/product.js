import { defineStore } from 'pinia';
import { ref } from 'vue';
import api from '@/js/services/api';

export const useProductStore = defineStore('product', () => {
  const products = ref([]);

  const setProducts = (data) => {
    products.value = data.data;
  };

  const deleteProduct = async (productId) => {
    try {
      await api.deleteProduct(productId);
      products.value = products.value.filter(product => product.id !== productId);
    } catch (err) {
      console.error('Failed to delete product', err);
    }
  };

  const loadProductsForBusiness = async (businessId) => {
    try {
      const res = await api.getProductsByBusiness(businessId);
      products.value = res.data.data;
    } catch (err) {
      console.error('Failed to load products', err);
    }
  };

  const loadProductsForCity = async () => {
    try {
      const res = await api.getTouristProducts();
      products.value = res.data.data;
    } catch (err) {
      console.error('Failed to load products for city', err);
    }
  };

  const addProduct = (product) => {
    if (!Array.isArray(products.value)) {
      products.value = [];
    }
    products.value.push(product);
  };

  const getProductById = (id) => {
    if (!Array.isArray(products.value)) return null;
    return products.value.find(prod => prod.id === Number(id)) || null;
  };

  return {
    products,
    deleteProduct,
    setProducts,
    loadProductsForBusiness,
    loadProductsForCity,
    addProduct,
    getProductById,
  };
});
