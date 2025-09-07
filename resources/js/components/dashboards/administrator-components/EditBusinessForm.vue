<template>
  <BaseForm @submit="onSubmit" :initialValues="initialValues" :validation-schema="businessValidationSchema" autocomplete="off">
    <div class="form-row">
      <BusinessNameField />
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
import { BusinessNameField, TaxNumberField, Location } from '@/js/components/common/form-fields';
import api from '@/js/services/api';

const props = defineProps({
  business: { type: Object, required: true }
});

const emit = defineEmits(['saved', 'cancel']);

const toast = useToast();

const businessValidationSchema = yup.object({
  businessName: yup.string().required('El nombre del negocio es obligatorio'),
  country: yup.object().required('El país es obligatorio'),
  state: yup.object().required('La provincia es obligatoria'),
  city: yup.object().required('La ciudad es obligatoria'),
  address: yup.string().required('La dirección es obligatoria'),
  postalCode: yup.string().required('El código postal es obligatorio')
});

const initialValues = computed(() => ({
  businessName: props.business?.name || '',
  taxNumber: props.business?.tax_number || '',
  address: props.business?.address || '',
  postalCode: props.business?.postal_code || '',
  country: props.business?.country || null,
  city: props.business?.city || null,
  state: props.business?.state || null,
}));

const onSubmit = async (values) => {
  try {
    const payload = {
      name: values.businessName,
      tax_number: values.taxNumber,
      address: values.address,
      postal_code: values.postalCode,
      city_id: values.city?.id,
      state_id: values.state?.id,
    };
    
    await api.updateBusiness(props.business.id, payload);
    toast.add({ 
      severity: 'success', 
      summary: 'Éxito', 
      detail: 'Negocio actualizado correctamente', 
      life: 3000 
    });
    emit('saved');
  } catch (error) {
    console.error('Error updating business:', error);
    toast.add({ 
      severity: 'error', 
      summary: 'Error', 
      detail: 'No se pudo actualizar el negocio', 
      life: 3000 
    });
  }
};
</script>