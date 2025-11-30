<template>
  <BaseForm @submit="onFormSubmit" :initialValues="formInitialValues">
    <div class="form-container">
      <TextField name="name" label="Nombre del Módulo" />

      <div class="form-row">
        <PriceField name="client_price" label="Precio del Plan para Clientes" />
        <PriceField name="agent_price" label="Precio del Plan para Agentes" />
      </div>

      <div class="form-row">
        <NumberField name="first_market_markup" label="Primer Sobrecargo de Marketplace (%)" />
        <NumberField name="second_market_markup" label="Segundo Sobrecargo de Marketplace (%)" />
      </div>

      <PriceField name="minimum_discount_threshold" label="Mínimo de Descuentos Requerido" />

      <NumberField name="plan_duration" label="Duración del Plan (días)" />

      <div class="form-actions">
        <Button type="submit" label="Actualizar" icon="pi pi-save" class="btn-primary" />
      </div>
    </div>
  </BaseForm>
</template>

<script setup>
import { computed } from 'vue'
import { Button } from 'primevue'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { TextField, NumberField, PriceField } from '@/js/components/common/form-fields'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'

const props = defineProps({
  module: { type: Object, required: true }
})

const emit = defineEmits(['saved'])
const toast = useToast()

const formInitialValues = computed(() => {
  return {
    name: props.module.name || '',
    client_price: props.module.client_price || '',
    agent_price: props.module.agent_price || '',
    first_market_markup: props.module.first_market_markup || '',
    second_market_markup: props.module.second_market_markup || '',
    minimum_discount_threshold: props.module.minimum_discount_threshold || '',
    plan_duration: props.module.plan_duration || ''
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
