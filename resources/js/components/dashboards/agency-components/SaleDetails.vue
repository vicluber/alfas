<template>
  <div class="dashboard-container bg-pattern-2">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-file-edit"></i>
          </div>
          <h1 class="dashboard-title">Detalles de Venta</h1>
          <p class="dashboard-subtitle">Revisa y gestiona los detalles de la venta seleccionada</p>
        </div>
      </div>

      <!-- Loading State -->
      <div class="dashboard-body" v-if="isLoading">
        <div class="modern-card">
          <div class="modern-card-body" style="text-align: center; padding: 3rem;">
            <i class="pi pi-spinner pi-spin" style="font-size: 2rem; color: #3291a1;"></i>
            <p style="margin-top: 1rem; color: #6c757d;">Cargando detalles de la venta...</p>
          </div>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body" v-else-if="sale">
        <BaseForm @submit="onFormSubmit" :initialValues="sale">

          <!-- Sale Information Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-info-circle"></i>
              <h3>Datos de la Venta</h3>
            </div>
            <div class="modern-card-body">
              <div class="form-row">
                <NumberField
                  name="id"
                  label="ID"
                  :initialValue="sale?.id"
                  className="form-field-full"
                  :disabled="true"
                />
                <InvoiceNumberField
                  name="invoiceNumber"
                  label="Número de Factura"
                  :initialValue="sale?.invoiceNumber"
                  className="form-field-full"
                  :disabled="true"
                />
              </div>
              <div class="form-row">
                <TextField
                  name="destination"
                  label="Destino"
                  :initialValue="sale?.destination"
                  :disabled="true"
                  className="form-field-full"
                />
                <PriceField
                  className="form-field-full"
                  :initialValue="Number(sale?.price)"
                  :disabled="true"
                />
              </div>
              <DateRangeField
                :initialStartDate="sale?.startDate"
                :initialFinishDate="sale?.finishDate"
                :disabled="true"
              />
            </div>
          </div>

          <!-- Contact Information Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-user"></i>
              <h3>Datos de Contacto</h3>
            </div>
            <div class="modern-card-body">
              <EmailField
                :initialValue="sale?.email"
                className="form-field-full"
                :disabled="true"
              />
            </div>
          </div>

          <!-- File Download Section -->
          <div class="modern-card" v-if="sale?.fileUrl">
            <div class="modern-card-header">
              <i class="pi pi-download"></i>
              <h3>Archivo de Factura</h3>
            </div>
            <div class="modern-card-body">
              <a :href="sale.fileUrl" class="create-action-btn" target="_blank" rel="noopener" style="text-decoration: none; display: inline-flex; align-items: center; gap: 0.5rem;">
                <i class="pi pi-file-pdf"></i>
                Descargar Factura
              </a>
            </div>
          </div>

          <!-- Actions Section -->
          <div class="form-actions">
            <Button
              type="submit"
              severity="success"
              label="Actualizar"
              class="create-action-btn"
              icon="pi pi-check"
            />
            <Button
              type="submit"
              severity="danger"
              label="Anular"
              class="create-action-btn"
              icon="pi pi-times"
            />
          </div>

        </BaseForm>
      </div>

      <!-- Error State -->
      <div class="dashboard-body" v-else>
        <div class="modern-card">
          <div class="modern-card-body" style="text-align: center; padding: 3rem;">
            <i class="pi pi-exclamation-triangle" style="font-size: 2rem; color: #ef4444;"></i>
            <p style="margin-top: 1rem; color: #6c757d;">No se pudo cargar la venta solicitada.</p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import router from "@/js/router"
import { ref, onMounted } from 'vue';
import { Button, useToast } from 'primevue';
import { useRoute } from 'vue-router';
import { NumberField, EmailField, DateRangeField, PriceField, InvoiceNumberField, TextField } from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';

import { useInvoiceStore } from '@/js/stores/invoice';
import { useUserStore } from '@/js/stores/user';

const route = useRoute();

const toast = useToast();
const invoiceStore = useInvoiceStore();
const userStore = useUserStore();

const sale = ref(null);
const isLoading = ref(true);

const fetchInvoice = async () => {
  const invoiceId = route.params.id;
  let invoice = invoiceStore.getInvoiceById(invoiceId);
  if (!invoice) {
    await invoiceStore.loadInvoices();
    invoice = invoiceStore.getInvoiceById(invoiceId);
  }

  if (!invoice) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Venta no encontrada.',
      life: 3000,
    });
    router.push('/');
    isLoading.value = false;
    return;
  }
  // Map the invoice structure into flat sale fields
  sale.value = {
    id: invoice.id,
    invoiceNumber: invoice.invoice_id,
    email: invoice.user_email || 'No disponible',
    destination: invoice.city_name || 'No disponible',
    price: Number(invoice.total_price),
    startDate: invoice.starting_date ? new Date(invoice.starting_date) : null,
    finishDate: invoice.ending_date ? new Date(invoice.ending_date) : null,
    fileUrl: invoice.file_path ? `/storage/${invoice.file_path}` : null,
  };
  
  isLoading.value = false;
};

onMounted(fetchInvoice);

const onFormSubmit = (formValues) => {
  console.log('Valores formulario:', formValues)
  try{
    // const saleResponse = api.createPlanSale(formValues);
  }
  catch (err){
    console.error(err.respose?.data?.message);
  }
}
</script>
