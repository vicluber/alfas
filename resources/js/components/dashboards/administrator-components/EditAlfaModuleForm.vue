<template>
  <BaseForm @submit="onFormSubmit" :initialValues="formInitialValues" :validation-schema="validationSchema">
    <div class="form-container">
      <TextField name="name" label="Nombre del Módulo" />

      <div class="form-row">
        <PriceField name="client_price" label="Precio del Plan para Clientes" />
        <PriceField name="agent_price" label="Precio del Plan para Agentes" />
      </div>

      <NumberField name="market_markup" label="Sobrecargo de Rincón de Descuentos (%)" />

      <PriceField name="minimum_discount_threshold" label="Mínimo de Descuentos Requerido" />

      <NumberField name="plan_duration" label="Duración del Plan (días)" />

      <NumberField name="marketplace_listing_duration" label="Duración en Rincón de Descuentos (días)" />

      <NumberField name="purchase_redemption_days" label="Días para canjear compra" />

      <div class="form-actions">
        <Button type="submit" label="Actualizar" icon="pi pi-save" class="btn-primary" />
      </div>
    </div>
  </BaseForm>
</template>

<script setup>
import { computed } from 'vue'
import { Button } from 'primevue'
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { TextField, NumberField, PriceField } from '@/js/components/common/form-fields'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'

const props = defineProps({
  module: { type: Object, required: true }
})

const emit = defineEmits(['saved'])
const toast = useToast()

// Local validation schema - ONLY fields in this edit form
const validationSchema = yup.object({
  name: yup.string().required('El nombre del módulo es obligatorio'),
  client_price: yup.number().required('El precio del cliente es obligatorio').min(0, 'El precio debe ser mayor o igual a 0'),
  agent_price: yup.number().required('El precio del agente es obligatorio').min(0, 'El precio debe ser mayor o igual a 0'),
  market_markup: yup.number().required('El sobrecargo del rincón de descuentos es obligatorio').min(0, 'El sobrecargo debe ser mayor o igual a 0').max(100, 'El sobrecargo debe ser menor o igual a 100'),
  minimum_discount_threshold: yup.number().required('El mínimo de descuentos es obligatorio').min(0, 'El mínimo debe ser mayor o igual a 0'),
  plan_duration: yup.number().required('La duración del plan es obligatoria').min(1, 'La duración debe ser al menos 1 día'),
  marketplace_listing_duration: yup.number().required('La duración en rincón de descuentos es obligatoria').min(1, 'Debe ser al menos 1 día'),
  purchase_redemption_days: yup.number().required('Los días para canjear son obligatorios').min(1, 'Debe ser al menos 1 día')
})

const formInitialValues = computed(() => {
  return {
    name: props.module.name || '',
    client_price: props.module.client_price || '',
    agent_price: props.module.agent_price || '',
    market_markup: props.module.market_markup || '',
    minimum_discount_threshold: props.module.minimum_discount_threshold || '',
    plan_duration: props.module.plan_duration || '',
    marketplace_listing_duration: props.module.marketplace_listing_duration || '',
    purchase_redemption_days: props.module.purchase_redemption_days || ''
  }
})

const onFormSubmit = async (values) => {
  try {
    await api.updateAlfaModule(props.module.id, values)
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Módulo actualizado correctamente',
      life: 3000
    })
    emit('saved')
  } catch (error) {
    console.error('Error updating module:', error)
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al actualizar el módulo',
      life: 3000
    })
  }
}
</script>

<style lang="scss" scoped>
.form-container {
  padding: 1rem 0;
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1rem;

  @media (max-width: 768px) {
    grid-template-columns: 1fr;
  }
}

.form-actions {
  display: flex;
  gap: 1rem;
  padding-top: 1.5rem;
  justify-content: flex-end;
}

.btn-primary {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border: none;
  color: white;
  padding: 0.75rem 1.5rem;
  border-radius: 8px;
  font-weight: 600;
  transition: all 0.3s ease;

  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
  }
}
</style>
