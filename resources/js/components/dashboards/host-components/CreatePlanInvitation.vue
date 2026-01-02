<template>
  <div class="dashboard-container bg-pattern-1">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-send"></i>
          </div>
          <h1 class="dashboard-title">Crear Invitación de Plan</h1>
          <p class="dashboard-subtitle">Invita a un usuario a adquirir un plan de descuentos especificando el período de validez</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        <BaseForm @submit="onSubmit" :validation-schema="validationSchema">

          <!-- User Invitation Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-user-plus"></i>
              <h3>Invitación de Usuario</h3>
            </div>
            <div class="modern-card-body">
              <EmailField className="form-field-full" />
            </div>
          </div>

          <!-- Plan Details Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-calendar"></i>
              <h3>Período del Plan</h3>
            </div>
            <div class="modern-card-body">
              <div class="field-wrapper">
                <DateRangeField />
              </div>
            </div>
          </div>

          <!-- Submit Section -->
          <div class="form-actions">
            <Button
              type="submit"
              label="Enviar Invitación"
              class="create-action-btn"
              icon="pi pi-send"
            />
          </div>

        </BaseForm>
      </div>
    </div>
  </div>
</template>

<script setup>
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, DateRangeField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'
import * as yup from 'yup'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'
import { useUserStore } from '@/js/stores/user'
import { usePeopleStore } from '@/js/stores/people'

const toast = useToast()
const userStore = useUserStore()
const peopleStore = usePeopleStore()

const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  startDate: yup.date().required('La fecha de inicio es obligatoria'),
  finishDate: yup.date().required('La fecha de fin es obligatoria').min(yup.ref('startDate'), 'La fecha de fin debe ser posterior a la fecha de inicio')
})

const onSubmit = async (values) => {
  try {
    const payload = {
      user_email: values.email,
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
