<template>
  <div class="grid-item">
    <div class="modern-card">
      <div class="modern-card-header">
        <i class="pi pi-user-plus"></i>
        <h3>Invitar Excepcional</h3>
      </div>
      <div class="modern-card-body">
        <BaseForm @submit="onInviteExternalUser" :validation-schema="inviteValidationSchema">
          <div class="form-group">
            <EmailField />
          </div>
          <div class="form-group">
            <AlfaModuleField />
          </div>
          <div class="form-actions">
            <Button type="submit" label="Enviar Invitación" class="action-btn" />
          </div>
        </BaseForm>
      </div>
    </div>
  </div>
</template>

<script setup>
import * as yup from 'yup'
import { Button } from 'primevue'
import { useToast } from 'primevue/usetoast'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, AlfaModuleField } from '@/js/components/common/form-fields'
import api from '@/js/services/api'

const toast = useToast()

const inviteValidationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  alfa_module_id: yup.number().required('Debe seleccionar un módulo')
})

const onInviteExternalUser = async (values) => {
  try {
    await api.sendExternalUserInvitation({
      email: values.email,
      alfa_module_id: values.alfa_module_id
    })
    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: 'Invitación de usuario externo enviada correctamente',
      life: 3000
    })
  } catch (err) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'No se pudo enviar la invitación de usuario externo',
      life: 3000
    })
  }
}
</script>
