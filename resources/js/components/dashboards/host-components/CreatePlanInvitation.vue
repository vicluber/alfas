<template>
  <div class="component-main">
    <BaseForm @submit="onSubmit">
      <div class="row">
        <EmailField className="col-12" />
      </div>
      <DateRangeField />
      <div class="row">
        <div class="col-12">
          <Button type="submit" severity="secondary" label="Enviar" class="w-100" />
        </div>
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, DateRangeField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'
import { useUserStore } from '@/js/stores/user'
import { usePeopleStore } from '@/js/stores/people'

const toast = useToast()
const userStore = useUserStore()
const peopleStore = usePeopleStore()

const onSubmit = async (values) => {
  try {
    const payload = {
      email: values.email,
      starting_date: values.startDate.toISOString().slice(0, 10),
      ending_date: values.finishDate.toISOString().slice(0, 10),
      agency_id: peopleStore.agencyId,
    }
    await api.createPlan(payload)
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Invitación enviada por correo', life: 3000 })
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo crear la invitación', life: 3000 })
  }
}
</script>
