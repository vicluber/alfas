<template>
  <div class="dashboard-container bg-pattern-1">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-shopping-cart"></i>
          </div>
          <h1 class="dashboard-title">Crear Nueva Venta</h1>
          <p class="dashboard-subtitle">Registra una nueva venta de paquete de viaje completando los datos del cliente y del paquete</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        <BaseForm @submit="onFormSubmit" autocomplete="off">

          <!-- Contact Information Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-user"></i>
              <h3>Datos de Contacto</h3>
            </div>
            <div class="modern-card-body">
              <EmailField className="col-12"/>
              
              <div class="mt-4">
                <p class="mb-3 text-muted">Dirección donde vive el cliente (para distribución de ingresos):</p>
                <Location 
                  ref="clientLocationRef"
                  stateClassName="col-12 col-md-6"
                  cityClassName="col-12 col-md-6"
                  neighborhoodClassName="col-12"
                  @country-selected="onClientCountrySelect"
                  @state-selected="onClientStateSelect"
                  @city-selected="onClientCitySelect"
                  @neighborhood-selected="onClientNeighborhoodSelect"
                />
              </div>
            </div>
          </div>

          <!-- Plan Information Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-map"></i>
              <h3>Datos del Plan</h3>
            </div>
            <div class="modern-card-body">
              <div class="form-row">
                <div class="field-wrapper">
                  <DestinationSelect />
                </div>
              </div>
              <div class="field-wrapper">
                <DateField 
                  name="startDate"
                  label="Fecha de inicio del plan"
                  className="col-12 col-md-6"
                  :minDate="new Date()"
                />
              </div>
            </div>
          </div>

          <!-- Package Information Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-briefcase"></i>
              <h3>Datos del Paquete</h3>
            </div>
            <div class="modern-card-body">
              <div class="form-row">
                <InvoiceNumberField className="form-field-full"/>
                <PriceField className="form-field-full"/>
              </div>
            </div>
          </div>

          <!-- File Upload Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-file"></i>
              <h3>Adjuntar Factura</h3>
            </div>
            <div class="modern-card-body">
              <FileUploadField name="file" @upload-success="onFileUpload"/>
            </div>
          </div>

          <!-- Submit Section -->
          <div class="form-actions">
            <Button
              type="submit"
              label="Crear Venta"
              :disabled="!fileUploadedSuccessfully"
              class="create-action-btn"
              icon="pi pi-check"
            />
          </div>

        </BaseForm>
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
  FileUploadField, InvoiceNumberField, PriceField, DateField,
  EmailField, DestinationSelect, Location
} from '@/js/components/common/form-fields';
import { ref, provide } from 'vue';
import { useInvoiceStore } from '@/js/stores/invoice';

const fileUploadedSuccessfully = ref(false);
provide('fileUploadedSuccessfully', fileUploadedSuccessfully);
const uploadedFileData = ref(null);
const onFileUpload = (data) => {
  uploadedFileData.value = data;
};

// Client location tracking
const clientLocationRef = ref(null);
const clientLocation = ref({
  country: null,
  state: null,
  city: null,
  neighborhood: null
});

const onClientCountrySelect = (country) => {
  clientLocation.value.country = country;
};

const onClientStateSelect = (state) => {
  clientLocation.value.state = state;
};

const onClientCitySelect = (city) => {
  clientLocation.value.city = city;
};

const onClientNeighborhoodSelect = (neighborhood) => {
  clientLocation.value.neighborhood = neighborhood;
};

const toast = useToast();
const router = useRouter();
const invoiceStore = useInvoiceStore();


const onFormSubmit = async (formValues) => {
  try {
    // Validate that client city is selected (only required for Argentina users)
    const isArgentinaUser = clientLocation.value.country && 
                           (clientLocation.value.country.id === 7 || clientLocation.value.country.country_name === 'Argentina');
    
    if (isArgentinaUser && !clientLocation.value.city) {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Por favor seleccione la ciudad donde vive el cliente.',
        life: 3000,
      });
      return;
    }

    const saleResponse = await api.createPlanSale({
      ...formValues,
      file: uploadedFileData.value,
      clientAddress: {
        state_id: clientLocation.value.state?.id,
        city_id: clientLocation.value.city?.id,
        neighborhood_id: clientLocation.value.neighborhood?.id,
      }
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
