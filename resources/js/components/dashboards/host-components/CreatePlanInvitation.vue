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
              <h3>Inicio del Plan</h3>
            </div>
            <div class="modern-card-body">
              <div class="field-wrapper">
                <DateField name="starting_at" label="Fecha de inicio" className="form-field-full" />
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
import { EmailField, DateField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'
import * as yup from 'yup'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'
const toast = useToast()

const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  starting_at: yup.date().required('La fecha de inicio es obligatoria'),
})

const onSubmit = async (values) => {
  try {
    const payload = {
      user_email: values.email,
      starting_at: values.starting_at.toISOString(),
    }
    const res = await api.createPlan(payload)
    const paymentUrl = res.data?.payment_url
    if (!paymentUrl) {
      throw new Error('No se recibió la URL de pago')
    }
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Redirigiendo a MercadoPago...', life: 3000 })
    window.location.href = paymentUrl
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: err.response?.data?.message || 'No se pudo crear la invitación', life: 5000 })
  }
}
</script>
