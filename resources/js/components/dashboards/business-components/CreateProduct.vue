<template>
  <div class="component-main">
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
    
    <h5>Datos del producto</h5>

    <div class="row">
      <NameProductField/> 
    </div>

    <div class="row">
      <DescriptionField />
    </div>

    <div class="row">
      <div class="col-6">
        <PriceField />
      </div>
      <div class="col-6">
        <DiscountPriceField />
      </div>
    </div>

    <div class="row mt-3" v-if="uploadedFileData">
        <div class="col-12">
            <h6>Imagen actual</h6>
            <img :src="`/storage/${uploadedFileData.stored_file_name}`" class="img-thumbnail" style="max-width: 200px; max-height: 200px;" alt="Imagen del producto">
            <a :href="`/storage/${uploadedFileData.stored_file_name}`" class="btn btn-sm btn-info ms-2" target="_blank" rel="noopener">
                Ver archivo
            </a>
        </div>
    </div>

    <div class="row">
      <FileUploadField name="file" @upload-success="onFileUpload"/>
    </div>
  
    <div class="">
      <Button type="submit" label="Enviar" class="mt-4 col-12" />
    </div>
  </Form>
  </div>
</template>

<script setup>
import api from '@/js/services/api';
import { Form } from '@primevue/forms';
import { Button } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { ref, reactive } from 'vue';
import { resolver } from '@/js/validations/formValidations.js';
import { useToast } from 'primevue/usetoast';
import { useUserStore } from '@/js/stores/user.js'
import { usePeopleStore } from '@/js/stores/people.js'
import { useProductStore } from '@/js/stores/product.js'
import { useRouter, useRoute } from 'vue-router';

import {
  FileUploadField, NameProductField, DescriptionField, PriceField, DiscountPriceField
} from '@/js/components/common/form-fields';

const productStore = useProductStore()
const userStore = useUserStore()
const peopleStore = usePeopleStore()
const toast = useToast()
const formValues = reactive({});
const uploadedFileData = ref(null);
const router = useRouter();

const onFileUpload = (data) => {
  uploadedFileData.value = data;
  console.log(uploadedFileData.value)
};

const onFormSubmit = async (form) => {
  if (!form.valid) {
    return;
  }

  const keyMap = {
    nameProduct: 'name',
    priceDiscount: 'discount',
  };

  for (const [key, state] of Object.entries(form.states)) {
    const newKey = keyMap[key] || key;
    formValues[newKey] = state.value;
  }
  formValues['business_id'] = peopleStore.businessId
  formValues['file'] = uploadedFileData.value

  try {
    await api.createProduct(formValues);
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: '¡Producto creado exitosamente!',
      life: 3000,
    });
    router.push('/business');

  } catch (err) {
    // Handle duplicate email error
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al crear el producto. Por favor, intenta de nuevo.',
      life: 3000,
    });
  }
};
</script>
