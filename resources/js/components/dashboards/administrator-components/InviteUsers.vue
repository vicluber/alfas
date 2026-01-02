<template>
  <div class="component-main">
    <h5 class="mb-3">Invitar Usuario de Agencia</h5>
    <BaseForm @submit="onInviteAgency" :validation-schema="inviteValidationSchema">
      <div class="row">
        <EmailField className="col-12" />
      </div>
      <div class="row">
        <AlfaModuleField className="col-12" />
      </div>
      <div class="row">
        <Button type="submit" label="Enviar" severity="secondary" class="mt-2 col-12" />
      </div>
    </BaseForm>

    <h5 class="mb-3 mt-5">Invitar Usuario de Negocio</h5>
    <BaseForm @submit="onInviteBusiness" :validation-schema="inviteValidationSchema">
      <div class="row">
        <EmailField className="col-12" />
      </div>
      <div class="row">
        <AlfaModuleField className="col-12" />
      </div>
      <div class="row">
        <Button type="submit" label="Enviar" severity="secondary" class="mt-2 col-12" />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, AlfaModuleField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'

const toast = useToast()

// Local validation schema - ONLY fields in the invite forms (email and alfa_module_id)
const inviteValidationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  alfa_module_id: yup.number().required('Debe seleccionar un módulo')
})

const sendInvite = async (email, role, alfa_module_id) => {
  try {
    await api.sendInvitation({ email, role, alfa_module_id })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Invitación enviada', life: 3000 })
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo enviar la invitación', life: 3000 })
  }
}

const onInviteAgency = async (values) => {
  await sendInvite(values.email, 'agency_user', values.alfa_module_id)
}

const onInviteBusiness = async (values) => {
  await sendInvite(values.email, 'business_user', values.alfa_module_id)
}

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
