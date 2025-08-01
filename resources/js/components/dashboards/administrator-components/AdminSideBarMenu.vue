<template>
  <div class="p-3 component-main">
    <div class="row">
      <div class="col-12">
        <div class="card mb-3">
          <div class="card-body">
            <h5 class="card-title">Invitar Usuario de Agencia</h5>
            <BaseForm @submit="onInviteAgency">
              <div class="row">
                <EmailField className="col-12" />
              </div>
              <div class="row">
                <Button type="submit" label="Enviar" severity="secondary" class="mt-2 col-12" />
              </div>
            </BaseForm>

            <h5 class="card-title mt-4">Invitar Usuario de Negocio</h5>
            <BaseForm @submit="onInviteBusiness">
              <div class="row">
                <EmailField className="col-12" />
              </div>
              <div class="row">
                <Button type="submit" label="Enviar" severity="secondary" class="mt-2 col-12" />
              </div>
            </BaseForm>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'

const toast = useToast()

const sendInvite = async (email, role) => {
  try {
    await api.sendInvitation({ email, role })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Invitación enviada', life: 3000 })
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo enviar la invitación', life: 3000 })
  }
}

const onInviteAgency = async (values) => {
  await sendInvite(values.email, 'agency_user')
}

const onInviteBusiness = async (values) => {
  await sendInvite(values.email, 'business_user')
}
</script>
