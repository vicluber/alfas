<template>
  <div class="component-main">
    <BaseForm :initialValues="agreement" :showSubmit="false" :validation-schema="validationSchema">
      <div class="row my-3">
        <h5 class="col-12">Datos del convenio</h5>
      </div>
      <div class="row">
        <NumberField name="id" label="ID" className="col-12 mb-3" :disabled="true" />
      </div>
      <DateRangeField :initialStartDate="agreement.startDate" :initialFinishDate="agreement.finishDate" :disabled="true" />
      <div class="row">
        <TextField name="status" :initialValue="agreement.status" label="Estado" :disabled="true" class="w-100" />
      </div>
      <div class="row my-3">
        <h5 class="col-12">Datos del Comercio</h5>
      </div>
      <div class="row">
        <TextField name="business_name" :initialValue="agreement.businessName" label="Nombre Comercio" :disabled="true" class="w-100" />
      </div>
      <div class="row">
        <TextField name="agency_name" :initialValue="agreement.agencyName" label="Agencia" :disabled="true" class="w-100" />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { NumberField, TextField, DateRangeField } from '@/js/components/common/form-fields'
import { useAgreementStore } from '@/js/stores/agreement'
import { computed } from 'vue'

// Minimal validation schema - display-only form, no validation needed
const validationSchema = yup.object({})

const agreementStore = useAgreementStore()

const agreement = computed(() => {
  const agr = agreementStore.agreements[0]
  if (!agr) {
    return {
      id: '',
      startDate: '',
      finishDate: '',
      status: '',
      businessName: '',
      agencyName: ''
    }
  }
  return {
    id: agr.id,
    startDate: agr.start_date,
    finishDate: agr.end_date,
    status: new Date(agr.end_date) >= new Date() ? 'Vigente' : 'Vencido',
    businessName: agr.business?.name || '',
    agencyName: agr.agency?.name || ''
  }
})
</script>
