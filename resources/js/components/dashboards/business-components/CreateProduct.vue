<template>
  <div class="p-3 component-main">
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

    <!-- <hr class="my-4" /> -->

    <!-- <h5>Imagen</h5>
    <FileUploadField /> -->
    <div class="">
      <Button type="submit" label="Enviar" class="mt-4 col-12" />
    </div>
  </Form>
  </div>
</template>

<script setup>
import { Form } from '@primevue/forms';
import { Button } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { ref, reactive } from 'vue';
import api from '@/js/services/api';
import { resolver } from '@/js/validations/formValidations.js';
import { useToast } from 'primevue/usetoast';
import { useUserStore } from '@/js/stores/user.js'
import { useProductStore } from '@/js/stores/product.js'
const toast = useToast()
const userStore = useUserStore()
const productStore = useProductStore()

import {
  FileUploadField, NameProductField, DescriptionField, PriceField, DiscountPriceField
} from '@/js/components/common/form-fields';

const formValues = reactive({});
// const toast = useToast();

const onFormSubmit = async (form) => {
  if (!form.valid) {
    return;
  }

  // the idea of keymap is matches camelCase field names with BDD field naming. 
  const keyMap = {
    nameProduct: 'name',
    priceDiscount: 'discount_price',
  };

  for (const [key, state] of Object.entries(form.states)) {
    const newKey = keyMap[key] || key;
    formValues[newKey] = state.value;
  }
  formValues['business_id'] = userStore.businessId

  try {
    const productResponse = await api.createProduct(formValues);
    productStore.addProduct(productResponse.data)
    toast.add({
      severity: 'success',
      summary: 'Success',
      detail: 'Sale created successfully!',
      life: 3000,
    });
  } catch (err) {
    // Handle duplicate email error
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Failed to create product. Please try again.',
      life: 3000,
    });
  }
};
</script>
