<template>
  <BaseForm @submit="onSubmit" :initialValues="initialValues" :validation-schema="agencyValidationSchema" autocomplete="off">
    <div class="form-row">
      <AgencyNameField />
      <EmailField />
    </div>
    <div class="form-row">
      <TaxNumberField />
    </div>
    <Location 
      :stateClassName="'col-6'"
      :cityClassName="'col-6'" 
    />
    <div class="form-actions">
      <Button 
        type="button"
        label="Cancelar" 
        icon="pi pi-times" 
        severity="secondary"
        @click="$emit('cancel')"
      />
      <Button 
        type="submit" 
        label="Guardar Cambios" 
        icon="pi pi-save" 
        class="create-action-btn"
      />
    </div>
  </BaseForm>
</template>

<script setup>
import { Button } from 'primevue';
import { computed } from 'vue';
import { useToast } from 'primevue/usetoast';
import * as yup from 'yup';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { AgencyNameField, EmailField, TaxNumberField, Location } from '@/js/components/common/form-fields';
import api from '@/js/services/api';

const props = defineProps({
  agency: { type: Object, required: true }
});

const emit = defineEmits(['saved', 'cancel']);

const toast = useToast();

const agencyValidationSchema = yup.object({
  agencyName: yup.string().required('El nombre de la agencia es obligatorio'),
  email: yup.string().email('Email inválido').required('El email es obligatorio'),
  country: yup.object().required('El país es obligatorio'),
  state: yup.object().required('La provincia es obligatoria'),
  city: yup.object().required('La ciudad es obligatoria'),
  address: yup.string().required('La dirección es obligatoria'),
  postalCode: yup.string().required('El código postal es obligatorio')
});

const initialValues = computed(() => ({
  agencyName: props.agency?.name || '',
  email: props.agency?.company_email || '',
  taxNumber: props.agency?.tax_number || '',
  address: props.agency?.address || '',
  postalCode: props.agency?.postal_code || '',
  country: props.agency?.country || null,
  city: props.agency?.city || null,
  state: props.agency?.state || null,
}));

const onSubmit = async (values) => {
  try {
    const payload = {
      name: values.agencyName,
      company_email: values.email,
      tax_number: values.taxNumber,
      address: values.address,
      postal_code: values.postalCode,
      city_id: values.city?.id,
      state_id: values.state?.id,
    };
    
    await api.updateAgency(props.agency.id, payload);
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Agencia actualizada correctamente', 
      life: 3000 
    });
    emit('saved');
  } catch (error) {
    console.error('Error updating agency:', error);
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: 'No se pudo actualizar la agencia', 
      life: 3000 
    });
  }
};
</script>