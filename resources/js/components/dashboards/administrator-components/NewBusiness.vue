<template>
  <BaseForm @submit="onFormSubmit" :initialValues="formInitialValues" className="container">
    <div class="row my-3">
      <div class="row">
        <h5 class="col-12">Datos del Negocio</h5>
      </div>
      <div class="row">
        <EmailField className="col-12" />
      </div>
    </div>

    <div class="row">
      <Button type="submit" severity="secondary" label="Enviar mail" class="mt-4 col-12" />
    </div>
  </BaseForm>
</template>

<script setup>
import { Button } from 'primevue';
import { EmailField } from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { useBusinessStore } from '@/js/stores/business';
import { useRouter } from 'vue-router';
import api from '../../../services/api';

const businessStore = useBusinessStore();
const router = useRouter();

const formInitialValues = {
  email: '',
};

const onFormSubmit = async (form) => {
  if (!form.valid) {
    return;
  }
  const formValues = {};
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }
  
  try {
    await api.createBusiness(formValues)
    .then(response => {
      console.log('Business created successfully:', response.data )
      router.push('/admin/businesses-table');
    })
    .catch(error => console.error('Error creating business:', error.catch) )
  } catch (error) {
    console.error('Error creating business:', error);
  }
};
</script>
