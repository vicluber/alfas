<template>
  <BaseForm v-if="!isLoading" @submit="onFormSubmit" :initialValues="sale">
    <div class="row my-3">
      <h5 class="col-12">Datos de la venta</h5>
    </div>

    <div class="row">
      <NumberField
        name="id"
        label="ID"
        :initialValue="sale?.id"
        className="col-12 mb-3"
        :disabled="true"
      />
    </div>

    <DateRangeField
      :initialStartDate="sale?.startDate"
      :initialFinishDate="sale?.finishDate"
    />

    <div class="row">
      <InvoiceNumberField
        name="invoiceNumber"
        label="Número de Factura"
        :initialValue="sale?.invoiceNumber"
        className="col-12 mb-3"
        :disabled="true"
      />
    </div>

    <div class="row">
      <TextField
        name="destination"
        label="Destino"
        :initialValue="sale?.destination"
        :disabled="true"
        class="w-100"
      />
    </div>

    <div class="row">
      <PriceField
        class="w-100"
        :initialValue="Number(sale?.price)"
        :disabled="true"
      />
    </div>

    <!-- ACA DEBERIA IR EL ARCHIVO DE LA FACTURA ADJUNTO -->
    <!-- <div class="row">
      <FormField v-slot="$field" name="invoice" :initialValue="sale?.invoice" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="invoice" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">Factura</label>
        </FloatLabel>
        <Message v-if="$form.invoice?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
    </div> -->
    
    <hr>
    <div class="row my-3">
      <h5 class="col-12">Datos de Contacto</h5>
    </div>

    <div class="row">
      <EmailField
        :initialValue="sale?.email"
        className="col-12"
        :disabled="true"
      />
    </div>

    <div class="row">
      <div class="col-6">
        <Button
          type="submit"
          severity="success"
          label="Actualizar"
          class="mt-4 col-12"
        />
      </div>
      <div class="col-6">
        <Button
          type="submit"
          severity="danger"
          label="Anular"
          class="mt-4 col-12"
        />
      </div>
    </div>
  </BaseForm>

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
    await invoiceStore.loadInvoicesForAgency(userStore.agencyId);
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
  // Map the nested structure into flat sale fields
  sale.value = {
    id: invoice.id,
    invoiceNumber: invoice.invoice_id,
    email: invoice.plan.user_email ?? '',
    destination: invoice.plan.city?.name || 'N/A', // fallback if not present
    price: Number(invoice.total_price),
    startDate: new Date(invoice.plan.starting_date),
    finishDate: new Date(invoice.plan.ending_date),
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
