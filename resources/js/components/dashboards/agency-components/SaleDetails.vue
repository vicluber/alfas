<template>
  <Form
    v-if="!isLoading"
    v-slot="$form"
    :resolver="yupResolver(resolver)"
    :validateOnSubmit="true"
    @submit="onFormSubmit"
    ref="formRef"
    class="container"
  >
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

    <div class="row">
      <DateRangeField
        :initialStartDate="sale?.startDate"
        :initialFinishDate="sale?.finishDate"
        :disabled="true"
      />
    </div>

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
  </Form>
</template>

<script setup>
import { ref, onMounted } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { useToast } from 'primevue/usetoast';
import { Form } from '@primevue/forms';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { resolver } from '@/js/validations/formValidations';
import NumberField from '../../common/form-fields/NumberField.vue';
import TextField from '../../common/form-fields/TextField.vue';
import EmailField from '../../common/form-fields/EmailField.vue';
import DateRangeField from '../../common/form-fields/DateRangeField.vue';
import PriceField from '../../common/form-fields/PriceField.vue';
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
    destiny: invoice.destiny || 'N/A', // fallback if not present
    price: Number(invoice.total_price),
    startDate: new Date(invoice.plan.starting_date),
    finishDate: new Date(invoice.plan.ending_date),
  };
  console.log(invoice)
  isLoading.value = false;
};

onMounted(fetchInvoice);

const onFormSubmit = (form) => {
  if (!form.valid) return;

  const formValues = {};
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }

  console.log('Formulario enviado:', formValues);
  // await api.updateSale(formValues); // or similar
};
</script>
