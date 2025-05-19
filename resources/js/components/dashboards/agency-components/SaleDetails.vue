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
        :initialValue="sale?.price"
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
      <Button type="submit" severity="secondary" label="Actualizar" class="mt-4 col-12"/>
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

const route = useRoute();
const saleID = route.params.id;

const isLoading = ref(true);
const toast = useToast();

const sale = ref(null)



onMounted(async () => {
  isLoading.value = true;
  try {

    // WE HAVE TO CHANGE THIS FOR A API REQUEST
    // const saleResponse = await api.getSaleByID(saleID);

    await new Promise(resolve => setTimeout(resolve, 1500)); 
    sale.value = {
      id: 20,
      firstName: 'Juan',
      lastName: 'Pérez',
      email: 'juan.perez@gmail.com',
      destiny: 'BARILOCHE',
      price: 400000,
      startDate: new Date(),
      finishDate: new Date(new Date().setDate(new Date().getDate() + 7))
    };
    isLoading.value = false;
    } catch (error) {
      console.error("Error fetching sale data:", error);
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Failed to get sale.',
        life: 3000,
      });
      router.push('/')
    }
});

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