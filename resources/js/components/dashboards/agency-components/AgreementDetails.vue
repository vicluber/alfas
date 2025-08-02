<template>

  <BaseForm v-if="!isLoading" @submit="onFormSubmit" :initialValues="agreement">
    <div class="row my-3">
      <h5 class="col-12">Datos del convenio</h5>
    </div>

    <div class="row">
      <NumberField
        name="id"
        label="ID"
        className="col-12 mb-3"
        :disabled="true"
      />
    </div>

    <DateRangeField
      :initialStartDate="agreement?.start_date"
      :initialFinishDate="agreement?.end_date"
    />

    <div class="row">
      <TextField
        name="agreement_type"
        :initialValue="agreement?.agreement_type"
        label="Tipo de convenio"
        :disabled="true"
        class="w-100"
      />
    </div>

    <div class="row my-3">
      <h5 class="col-12">Datos del Comercio</h5>
    </div>

    <div class="row">
      <TextField
        name="business_name"
        :initialValue="agreement?.business.name"
        label="Nombre Comercio"
        :disabled="true"
        class="w-100"
      />
    </div>

    <div class="row">
      <TextField
        name="address"
        :initialValue="agreement?.business.address"
        label="Dirección"
        :disabled="true"
        class="w-100"
      />
    </div>
    <div class="row">
      <TextField
        name="postalCode"
        :initialValue="agreement?.business.postal_code"
        label="Código Postal"
        :disabled="true"
        class="w-100"
      />
    </div>

    <div class="row my-3">
      <h5 class="col-12">Agencia</h5>
    </div>

    <div class="row">
      <TextField
        name="agency_name"
        :initialValue="agreement?.agency.name"
        label="Nombre Agencia"
        :disabled="true"
        class="w-100"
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
import { NumberField, TextField, EmailField, DateRangeField, PriceField } from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';

import { useAgreementStore } from '@/js/stores/agreement';
const route = useRoute();

const toast = useToast();
const agreementStore = useAgreementStore();

const agreement = ref(null);
const isLoading = ref(true);

const fetchAgreement = async () => {
  const agreementId = route.params.id;
  const agreementReponse = await agreementStore.getAgreementById(agreementId);

  if (!agreementReponse) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Acuerdo no encontrado.',
      life: 3000,
    });
    router.push('/');
    return;
  }
  agreement.value = {
    id: agreementReponse.id,
    startDate: new Date(agreementReponse.start_date),
    finishDate: new Date(agreementReponse.end_date),
    business: agreementReponse.business,
    agency: agreementReponse.agency,
    agreement_type: (agreementReponse.profil == 1) ? 'Convenio' : 'Sin fines de lucro',
  };

  isLoading.value = false;
};

onMounted(fetchAgreement);

const onFormSubmit = (formValues) => {
  console.log('Valores formulario:', formValues)
  try{
    // const response = api.createPlanSale(formValues);
    console.log('Acuerdo creado:', response);
  }
  catch (err){
    console.error(err.respose?.data?.message);
  }
}
</script>
