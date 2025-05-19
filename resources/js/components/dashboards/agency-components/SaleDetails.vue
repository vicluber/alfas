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
      <TextField
        name="destiny"
        label="Destino"
        :initialValue="sale?.destiny"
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
      <h5 class="col-12">Datos del cliente</h5>
    </div>

    <div class="row">
      <TextField
        name="firstName"
        label="Nombre"
        :initialValue="sale?.firstName"
        className="col-6"
        :disabled="true"
      />
      <TextField
        name="lastName"
        label="Apellido"
        :initialValue="sale?.lastName"
        className="col-6"
        :disabled="true"
      />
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
import { onMounted, ref } from 'vue';
import { Button, useToast } from 'primevue';
import { useRoute } from 'vue-router';
import NumberField from '../../common/form-fields/NumberField.vue';
import TextField from '../../common/form-fields/TextField.vue';
import EmailField from '../../common/form-fields/EmailField.vue';
import DateRangeField from '../../common/form-fields/DateRangeField.vue';
import PriceField from '../../common/form-fields/PriceField.vue';
import BaseForm from '../../common/BaseForm.vue';

import { useInvoiceStore } from '@/js/stores/invoice';
import { Button } from 'primevue';
const route = useRoute();
const router = useRouter();
const toast = useToast();
const invoiceStore = useInvoiceStore();

const sale = ref(null);
const isLoading = ref(true);

const fetchInvoice = () => {
  const invoiceId = route.params.id;
  const invoice = invoiceStore.getInvoiceById(invoiceId);

  if (!invoice) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Venta no encontrada.',
      life: 3000,
    });
    router.push('/');
    return;
  }
  
  // Map the nested structure into flat sale fields
  sale.value = {
    id: invoice.id,
    firstName: invoice.person.first_name,
    lastName: invoice.person.last_name,
    email: invoice.person.user?.email || '',
    destiny: invoice.plan.city.name || 'N/A', // fallback if not present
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
    console.log('Venta creada:', saleResponse);
  }
  catch (err){
    console.error(err.respose?.data?.message);
  }
}
</script>
