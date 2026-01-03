<template>
  <div class="dashboard-container">
    <div class="bg-pattern-5">
      <div class="dashboard-content">
        <div class="dashboard-header">
          <div class="dashboard-header-content">
            <div class="dashboard-header-icon">
              <i class="pi pi-pencil"></i>
            </div>
            <h2 class="dashboard-title">Editar Producto</h2>
            <p class="dashboard-subtitle">Modifica los datos del producto y guarda los cambios</p>
          </div>
        </div>
        
        <div class="dashboard-body">
          <div class="modern-card" v-if="!isLoading">
            <div class="modern-card-body">
              <BaseForm @submit="onFormSubmit" :initialValues="product" :validation-schema="validationSchema" class="w-100">
                <div class="form-group">
                  <TextField name="nameProduct" label="Nombre del Producto" />
                </div>

                <div class="form-group">
                  <DescriptionField />
                </div>

                <div class="form-group">
                  <CategoriesFieldByModule :alfa-module-id="businessModuleId" />
                </div>

                <div class="form-row">
                  <div class="form-col">
                    <PriceField />
                  </div>
                  <div class="form-col">
                    <DiscountPriceField />
                  </div>
                </div>

                <div class="image-preview-section" v-if="product?.filePath">
                  <h6>Imagen actual</h6>
                  <div class="current-image-container">
                    <img :src="product.filePath" class="current-image" alt="Imagen del producto">
                    <a :href="product.filePath" class="view-link" target="_blank" rel="noopener">
                      <i class="pi pi-external-link"></i>
                      Ver archivo
                    </a>
                  </div>
                </div>

                <div class="form-actions">
                  <Button type="submit" label="Actualizar Producto" class="action-btn" />
                </div>
              </BaseForm>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import api from '@/js/services/api';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { Button } from 'primevue';
import { useToast } from 'primevue/usetoast';
import * as yup from 'yup';
import { useUserStore } from '@/js/stores/user';
import { usePeopleStore } from '@/js/stores/people';
import { useRouter, useRoute } from 'vue-router';
import { ref, onMounted, reactive, provide, computed } from 'vue';
import { useProductStore } from '@/js/stores/product.js';
import {
  TextField,
  DescriptionField,
  PriceField,
  DiscountPriceField,
  FileUploadField,
  CategoriesFieldByModule
} from '@/js/components/common/form-fields';

const router = useRouter();
const route = useRoute();
const toast = useToast();
const productStore = useProductStore();
const userStore = useUserStore();
const peopleStore = usePeopleStore();
const product = ref(null);
const isLoading = ref(true);
const uploadedFileData = ref(null);
const businessModuleId = computed(() => peopleStore.currentPerson?.business?.alfa_module_id || null);

const validationSchema = yup.object({
  nameProduct: yup.string().required('El nombre del producto es obligatorio'),
  description: yup.string().required('La descripción es obligatoria'),
  price: yup.number().positive('El precio debe ser mayor a 0').required('El precio es obligatorio'),
  priceDiscount: yup.number().min(0, 'El descuento no puede ser negativo').max(100, 'El descuento no puede ser mayor a 100').required('El descuento es obligatorio'),
  categories: yup.array()  // Optional - no minimum required
});

// provide('fileUploadedSuccessfully', ref(true));

// const onFileUpload = (data) => {
//     uploadedFileData.value = data;
// };

const fetchProduct = async () => {
    const productId = route.params.id;
    let fetchedProduct = productStore.getProductById(productId);

    if (!fetchedProduct) {
        await productStore.loadProductsForBusiness(peopleStore.businessId);
        fetchedProduct = productStore.getProductById(productId);
    }

    if (!fetchedProduct) {
        toast.add({
            severity: 'error',
            summary: 'Error',
            detail: 'Producto no encontrado.',
            life: 3000,
        });
        router.push('/business'); // Redirect to a relevant page
        isLoading.value = false;
        return;
    }

    console.log('Fetched Product:', fetchedProduct)
    product.value = {
        id: fetchedProduct.id,
        nameProduct: fetchedProduct.name,
        description: fetchedProduct.description,
        price: Number(fetchedProduct.price),
        priceDiscount: Number(fetchedProduct.discount),
        categories: fetchedProduct.categories ? fetchedProduct.categories.map(cat => cat.id) : [],
        filePath: fetchedProduct.file ? `/storage/${fetchedProduct.file.file_path}` : null,
    };
    isLoading.value = false;
};

onMounted(fetchProduct);

const onFormSubmit = async (values) => {
  // if (!form.valid) {
    //   return;
    // }
    
  console.log('Valores del formulario:', values)

  const keyMap = {
      nameProduct: 'name',
      priceDiscount: 'discount',
  };

  // Transforma los valores del formulario para que coincidan con lo que espera la API.
  const payload = Object.fromEntries(
    Object.entries(values).map(([key, value]) => [keyMap[key] || key, value])
  );
  if (!Array.isArray(payload.categories)) {
    delete payload.categories;
  }

  // if (uploadedFileData.value) {
  //     payload.file = uploadedFileData.value;
  // }

  try {
      const response = await api.updateProduct(product.value.id, payload);
      const updatedProduct = response.data?.data || response.data;
      
      // Update the product in the store with the response shape (includes categories)
      if (updatedProduct) {
        productStore.updateProduct(product.value.id, updatedProduct);
      }
      
      toast.add({
          severity: 'success',
          summary: 'Éxito',
          detail: 'Producto actualizado correctamente.',
          life: 3000,
      });
      router.push('/business');
  } catch (err) {
      toast.add({
          severity: 'error',
          summary: 'Error',
          detail: 'No se pudo actualizar el producto. Intente de nuevo.',
          life: 3000,
      });
      console.error(err);
  }
};
</script>

<style lang="scss" scoped>
.form-group {
  margin-bottom: 1.5rem;
}

.form-row {
  display: flex;
  gap: 1rem;
  margin-bottom: 1.5rem;
  
  @media (max-width: 768px) {
    flex-direction: column;
    gap: 1.5rem;
  }
}

.form-col {
  flex: 1;
}

.image-preview-section {
  margin-bottom: 1.5rem;
  
  h6 {
    margin-bottom: 1rem;
    color: #495057;
    font-weight: 600;
  }
}

.current-image-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1rem;
  padding: 1rem;
  background: #f8f9fa;
  border-radius: 8px;
  border: 2px dashed #dee2e6;
}

.current-image {
  max-width: 200px;
  max-height: 200px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.view-link {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  color: #3291a1;
  text-decoration: none;
  font-size: 0.9rem;
  
  &:hover {
    color: #267078;
  }
}

.form-actions {
  display: flex;
  justify-content: center;
  margin-top: 2rem;
}
</style>
