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
                  <EmailField className="modern-field full-width"/>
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
                  <InvoiceNumberField className="modern-field"/>
                  <PriceField className="modern-field"/>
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
                class="submit-btn"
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
        detail: 'El correo electrónico ya existe en la base de datos.',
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
/* Main Container */
.create-sale-container {
  min-height: 100vh;
  padding: 2rem;
}

.sale-background {
  min-height: calc(100vh - 4rem);
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  position: relative;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 20px 60px rgba(50, 145, 161, 0.2);
}

.sale-background::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="sale-pattern" width="50" height="50" patternUnits="userSpaceOnUse"><circle cx="25" cy="25" r="2" fill="rgba(255,255,255,0.1)"/><circle cx="10" cy="10" r="1" fill="rgba(255,255,255,0.05)"/><circle cx="40" cy="15" r="1.5" fill="rgba(255,255,255,0.08)"/></pattern></defs><rect width="100" height="100" fill="url(%23sale-pattern)"/></svg>');
  opacity: 0.3;
}

.sale-content {
  position: relative;
  z-index: 1;
  padding: 3rem;
  height: 100%;
}

/* Header Section */
.sale-header {
  text-align: center;
  color: white;
  margin-bottom: 3rem;
  animation: fadeInUp 0.8s ease-out;
}

.header-content {
  max-width: 600px;
  margin: 0 auto;
}

.header-icon {
  font-size: 4rem;
  color: $highlight-primary;
  margin-bottom: 1.5rem;
  text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
  animation: brandPulse 3s ease-in-out infinite;
}

.sale-title {
  font-size: 2.5rem;
  font-weight: 800;
  margin-bottom: 1rem;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  line-height: 1.2;
}

.sale-subtitle {
  font-size: 1.2rem;
  opacity: 0.9;
  line-height: 1.6;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Form Container */
.form-container {
  max-width: 800px;
  margin: 0 auto;
  animation: slideInUp 0.8s ease-out 0.2s both;
}

.sale-form {
  display: flex;
  flex-direction: column;
  gap: 2rem;
}

/* Form Sections */
.form-section {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  transition: all 0.4s ease;
}

.form-section:hover {
  transform: translateY(-4px);
  box-shadow: 0 20px 60px rgba(50, 145, 161, 0.15);
}

/* Section Headers */
.section-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  position: relative;
  overflow: hidden;
  padding: 1.25rem 1.5rem;
}

.section-header::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="section-pattern" width="30" height="30" patternUnits="userSpaceOnUse"><circle cx="15" cy="15" r="1.5" fill="rgba(255,255,255,0.1)"/><circle cx="5" cy="5" r="0.8" fill="rgba(255,255,255,0.05)"/></pattern></defs><rect width="100" height="100" fill="url(%23section-pattern)"/></svg>');
  opacity: 0.3;
}

.section-header-content {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  gap: 1rem;
}

.section-icon {
  font-size: 1.3rem;
  color: $highlight-primary;
  text-shadow: 0 2px 10px rgba($highlight-primary, 0.3);
}

.section-title {
  font-size: 1.2rem;
  font-weight: 700;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Section Body */
.section-body {
  padding: 2rem;
}

/* Form Grid */
.form-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 1.5rem;
  align-items: start;
}

.full-width {
  grid-column: 1 / -1;
}

.field-wrapper {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

/* Form Field Styling */
:deep(.modern-field) {
  width: 100%;
}

:deep(.modern-field .p-inputtext) {
  width: 100%;
  padding: 1rem 1.25rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

:deep(.modern-field .p-inputtext:focus) {
  outline: none;
  border-color: $brand-primary;
  box-shadow: 0 0 0 3px rgba($brand-primary, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

:deep(.modern-field .p-inputtext:hover) {
  border-color: rgba($brand-primary, 0.5);
}

:deep(.modern-field .p-inputnumber-input) {
  width: 100%;
  padding: 1rem 1.25rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

:deep(.modern-field .p-inputnumber-input:focus) {
  outline: none;
  border-color: $brand-primary;
  box-shadow: 0 0 0 3px rgba($brand-primary, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

/* Select and Dropdown Styling */
:deep(.p-dropdown) {
  width: 100%;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

:deep(.p-dropdown:hover) {
  border-color: rgba($brand-primary, 0.5);
}

:deep(.p-dropdown.p-focus) {
  outline: none;
  border-color: $brand-primary;
  box-shadow: 0 0 0 3px rgba($brand-primary, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
}

:deep(.p-dropdown .p-dropdown-label) {
  padding: 1rem 1.25rem;
  font-size: 1rem;
}

/* Date Range Field Styling */
:deep(.p-calendar) {
  width: 100%;
}

:deep(.p-calendar .p-inputtext) {
  width: 100%;
  padding: 1rem 1.25rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

:deep(.p-calendar .p-inputtext:focus) {
  outline: none;
  border-color: $brand-primary;
  box-shadow: 0 0 0 3px rgba($brand-primary, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

/* File Upload Styling */
:deep(.p-fileupload) {
  border: 2px dashed #e5e7eb;
  border-radius: 12px;
  background: #f8f9fa;
  transition: all 0.3s ease;
}

:deep(.p-fileupload:hover) {
  border-color: rgba($brand-primary, 0.5);
  background: rgba($brand-primary, 0.02);
}

:deep(.p-fileupload.p-fileupload-advanced .p-fileupload-buttonbar) {
  background: transparent;
  border: none;
  padding: 1.5rem;
}

/* Submit Section */
.submit-section {
  text-align: center;
  margin-top: 1rem;
}

:deep(.submit-btn) {
  background: linear-gradient(135deg, $highlight-primary 0%, $highlight-secondary 100%);
  border: none;
  border-radius: 12px;
  padding: 1.25rem 3rem;
  font-weight: 600;
  font-size: 1.1rem;
  color: white;
  transition: all 0.3s ease;
  box-shadow: 0 6px 20px rgba($highlight-primary, 0.3);
  text-transform: none;
  letter-spacing: 0.5px;
  min-width: 200px;
}

:deep(.submit-btn:hover:not(.p-disabled)) {
  transform: translateY(-3px);
  box-shadow: 0 12px 35px rgba($highlight-primary, 0.4);
  background: linear-gradient(135deg, $highlight-secondary 0%, $highlight-primary 100%);
}

:deep(.submit-btn:active) {
  transform: translateY(-1px);
}

:deep(.submit-btn.p-disabled) {
  background: #e5e7eb;
  color: #9ca3af;
  box-shadow: none;
  cursor: not-allowed;
}

/* Animations */
@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes slideInUp {
  from {
    opacity: 0;
    transform: translateY(50px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes brandPulse {
  0%, 100% { 
    transform: scale(1); 
    text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
  }
  50% { 
    transform: scale(1.05); 
    text-shadow: 0 6px 25px rgba($highlight-primary, 0.5);
  }
}

/* Responsive Design */
@media (max-width: 1024px) {
  .form-grid {
    grid-template-columns: 1fr;
  }
  
  .sale-content {
    padding: 2rem;
  }
}

@media (max-width: 768px) {
  .create-sale-container {
    padding: 1rem;
  }
  
  .sale-content {
    padding: 1.5rem;
  }
  
  .sale-title {
    font-size: 2rem;
  }
  
  .sale-subtitle {
    font-size: 1rem;
  }
  
  .header-icon {
    font-size: 3rem;
  }
  
  .section-body {
    padding: 1.5rem;
  }
  
  .section-header {
    padding: 1rem 1.5rem;
  }
  
  .form-grid {
    gap: 1rem;
  }
}

@media (max-width: 480px) {
  .sale-title {
    font-size: 1.8rem;
  }
  
  .header-icon {
    font-size: 2.5rem;
  }
  
  .section-body {
    padding: 1rem;
  }
  
  .form-grid {
    gap: 0.75rem;
  }
  
  :deep(.submit-btn) {
    width: 100%;
    padding: 1rem 2rem;
  }
}
</style>