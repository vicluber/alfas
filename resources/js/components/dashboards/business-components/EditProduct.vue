<template>
  <div class="component-main">
    <BaseForm v-if="!isLoading" @submit="onFormSubmit" :initialValues="product" class="w-100">
    <div class="row my-3">
        <h5 class="col-12">Editar Producto</h5>
        <p class="col-12 text-muted">Modifica los datos del producto y guarda los cambios.</p>
    </div>

    <div class="row">
      <NameProductField className="col-12" />
    </div>

    <div class="row">
      <DescriptionField className="col-12" />
    </div>

    <div class="row">
      <PriceField className="col-6" />
      <DiscountPriceField className="col-6"/>
    </div>

    <div class="row mt-3" v-if="product?.filePath">
        <div class="col-12">
            <h6>Imagen actual</h6>
            <img :src="product.filePath" class="img-thumbnail" style="max-width: 200px; max-height: 200px;" alt="Imagen del producto">
            <a :href="product.filePath" class="btn btn-sm btn-info ms-2" target="_blank" rel="noopener">
                Ver archivo
            </a>
        </div>
    </div>

    <!-- <div class="row mt-3">
        <FileUploadField name="file" label="Cambiar imagen/archivo" @upload-success="onFileUpload" />
    </div> -->

    <div class="row">
        <div class="col-12">
            <Button type="submit" label="Actualizar Producto" class="mt-4 w-100" />
        </div>
    </div>
    </BaseForm>
  </div>
</template>

<script setup>
import api from '@/js/services/api';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { Button } from 'primevue';
import { useToast } from 'primevue/usetoast';
import { useUserStore } from '@/js/stores/user';
import { usePeopleStore } from '@/js/stores/people';
import { useRouter, useRoute } from 'vue-router';
import { ref, onMounted, reactive, provide } from 'vue';
import { useProductStore } from '@/js/stores/product.js';
import { NameProductField, DescriptionField, PriceField, DiscountPriceField, FileUploadField } from '@/js/components/common/form-fields';

const router = useRouter();
const route = useRoute();
const toast = useToast();
const productStore = useProductStore();
const userStore = useUserStore();
const peopleStore = usePeopleStore();
const product = ref(null);
const isLoading = ref(true);
const uploadedFileData = ref(null);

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

  // if (uploadedFileData.value) {
  //     payload.file = uploadedFileData.value;
  // }

  try {
      await api.updateProduct(product.value.id, payload);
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
