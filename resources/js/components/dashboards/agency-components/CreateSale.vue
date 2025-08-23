<template>
  <div class="create-sale-container">
    <div class="sale-background">
      <div class="sale-content">
        
        <!-- Header Section -->
        <div class="sale-header">
          <div class="header-content">

            <h1 class="sale-title">Crear Nueva Venta</h1>
            <p class="sale-subtitle">Registra una nueva venta de paquete de viaje completando los datos del cliente y del paquete</p>
          </div>
        </div>

        <!-- Form Content -->
        <div class="form-container">
          <BaseForm @submit="onFormSubmit" autocomplete="off" class="sale-form">

            <!-- Contact Information Section -->
            <div class="form-section">
              <div class="section-header">
                <div class="section-header-content">
                  <i class="pi pi-user section-icon"></i>
                  <h3 class="section-title">Datos de Contacto</h3>
                </div>
              </div>
              <div class="section-body">
                <div class="form-grid">
                  <EmailField className="form-field-full full-width"/>
                  <div class="field-wrapper full-width">
                    <DestinationSelect />
                  </div>
                </div>
              </div>
            </div>

            <!-- Package Information Section -->
            <div class="form-section">
              <div class="section-header">
                <div class="section-header-content">
                  <i class="pi pi-briefcase section-icon"></i>
                  <h3 class="section-title">Datos del Paquete</h3>
                </div>
              </div>
              <div class="section-body">
                <div class="form-grid">
                  <div class="field-wrapper full-width">
                    <DateRangeField />
                  </div>
                  <InvoiceNumberField className="form-field-full"/>
                  <PriceField className="form-field-full"/>
                </div>
              </div>
            </div>

            <!-- File Upload Section -->
            <div class="form-section">
              <div class="section-header">
                <div class="section-header-content">
                  <i class="pi pi-file section-icon"></i>
                  <h3 class="section-title">Adjuntar Factura</h3>
                </div>
              </div>
              <div class="section-body">
                <div class="form-grid">
                  <div class="field-wrapper full-width">
                    <FileUploadField name="file" @upload-success="onFileUpload"/>
                  </div>
                </div>
              </div>
            </div>

            <!-- Submit Section -->
            <div class="submit-section">
              <Button
                type="submit"
                label="Crear Venta"
                :disabled="!fileUploadedSuccessfully"
                class="btn-primary submit-btn"
                icon="pi pi-check"
              />
            </div>

          </BaseForm>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { useToast } from 'primevue/usetoast';
import { useRouter } from 'vue-router';
import api from '@/js/services/api';
import BaseForm from '../../common/BaseForm.vue';

import {
  FileUploadField, InvoiceNumberField, PriceField, DateRangeField,
  EmailField, DestinationSelect
} from '@/js/components/common/form-fields';
import { ref, provide } from 'vue';
import { useInvoiceStore } from '@/js/stores/invoice';

const fileUploadedSuccessfully = ref(false);
provide('fileUploadedSuccessfully', fileUploadedSuccessfully);
const uploadedFileData = ref(null);
const onFileUpload = (data) => {
  uploadedFileData.value = data;
};
const toast = useToast();
const router = useRouter();
const invoiceStore = useInvoiceStore();


const onFormSubmit = async (formValues) => {
  try {
    const saleResponse = await api.createPlanSale({
      ...formValues,
      file: uploadedFileData.value,
    });

    const invoiceData = {
      ...saleResponse.data.invoice,
      plan: saleResponse.data.plan,
    };

    invoiceStore.addInvoice(invoiceData);
    invoiceStore.selectInvoice(invoiceData);

    const saleId = saleResponse.data?.sale_id;
    if (saleId) {
      toast.add({
        severity: 'success',
        summary: 'Éxito',
        detail: '¡Venta creada exitosamente! Redirigiendo...',
        life: 3000,
      });

      setTimeout(() => {
        router.push(`/sale/details/${saleId}`);
      }, 1000);
    }
  } catch (err) {
    if (err.response?.status === 422 && err.response?.data?.message === 'The email already exists in the database.') {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'El email ya existe en la base de datos.',
        life: 3000,
      });
    } else {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Error al crear la venta. Por favor, inténtelo de nuevo.',
        life: 3000,
      });
    }
  }
};
</script>

<style lang="scss" scoped>
@import '/resources/css/create-sale.scss';
</style>