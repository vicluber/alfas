<template>
  <Toast />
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
import { Button, Toast, useToast } from 'primevue';
import { EmailField } from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { useBusinessStore } from '@/js/stores/business';
import { useRouter } from 'vue-router';
import api from '../../../services/api';

const toast = useToast();
const businessStore = useBusinessStore();
const router = useRouter();

const formInitialValues = {
  email: '',
};

const onFormSubmit = async (form) => {

  try {
    await api.createBusiness(form);
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Mail de creación de negocio enviado correctamente.', 
      life: 3000 
    });
    setTimeout(() => router.push('/admin'), 1500);
  } catch (error) {
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: error.response?.data?.message || 'No se pudo enviar el mail.', 
      life: 3000 
    });
    console.error('Error creating business:', error);
  }
};
</script>
