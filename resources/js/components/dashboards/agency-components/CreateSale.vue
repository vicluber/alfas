<template>
  <div class="dashboard-container bg-pattern-1">
    <div class="dashboard-content">
      
      <!-- Header Section -->
      <div class="dashboard-header">
        <div class="dashboard-header-content">
          <div class="dashboard-header-icon">
            <i class="pi pi-shopping-cart"></i>
          </div>
          <h1 class="dashboard-title">Nueva activación</h1>
          <p class="dashboard-subtitle">Registra la activación de un plan completando los datos del cliente</p>
        </div>
      </div>

      <!-- Main Content -->
      <div class="dashboard-body">
        <BaseForm @submit="onFormSubmit" :validation-schema="validationSchema" autocomplete="off">

          <!-- Contact Information Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-user"></i>
              <h3>Datos de Contacto</h3>
            </div>
            <div class="modern-card-body">
              <EmailField className="col-12"/>
              
              <div class="mt-4">
                <p class="mb-3 text-muted">Dirección donde vive el cliente (para distribución de ingresos):</p>
                <Location 
                  ref="clientLocationRef"
                  stateClassName="col-12"
                  cityClassName="col-12"
                  neighborhoodClassName="col-12"
                  @country-selected="onClientCountrySelect"
                  @state-selected="onClientStateSelect"
                  @city-selected="onClientCitySelect"
                  @neighborhood-selected="onClientNeighborhoodSelect"
                />
              </div>
            </div>
          </div>

          <!-- Plan Information Section -->
          <div class="modern-card">
            <div class="modern-card-header">
              <i class="pi pi-map"></i>
              <h3>Datos del Plan</h3>
            </div>
            <div class="modern-card-body">
              <div class="form-row">
                <div class="field-wrapper">
                  <DestinationSelect />
                </div>
              </div>
              <div class="field-wrapper">
                <DateField 
                  name="startDate"
                  label="Fecha de inicio del plan"
                  className="col-12"
                  :minDate="new Date()"
                />
              </div>
            </div>
          </div>


          <!-- Submit Section -->
          <div class="form-actions">
            <Button
              type="submit"
              label="Crear Venta"
              class="create-action-btn"
              icon="pi pi-check"
            />
          </div>

        </BaseForm>
      </div>
    </div>
  </div>
</template>

<script setup>
import { Button } from 'primevue';
import { useToast } from 'primevue/usetoast';
import * as yup from 'yup';
import api from '@/js/services/api';
import BaseForm from '../../common/BaseForm.vue';

import {
  DateField, EmailField, DestinationSelect, Location
} from '@/js/components/common/form-fields';
import { ref } from 'vue';
import { NEIGHBORHOOD_CITIES } from '@/js/enums/neighborhoodCities';

const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  state: yup.mixed().required('Debe seleccionar una provincia'),
  city: yup.mixed().required('Debe seleccionar una ciudad'),
  destination: yup.mixed().required('Debe seleccionar un destino'),
  // Barrio is mandatory when the destination city has real neighborhoods (CABA, Córdoba, ...),
  // because zone-scoped revenue distribution maps that neighborhood to its alfa_zone.
  destination_neighborhood: yup.mixed().when('destination', {
    is: (dest) => !!dest && NEIGHBORHOOD_CITIES.includes(dest.id),
    then: (schema) => schema.required('Debe seleccionar un barrio'),
    otherwise: (schema) => schema.nullable(),
  }),
  startDate: yup.date().required('La fecha de inicio es obligatoria')
});


// Client location tracking
const clientLocationRef = ref(null);
const clientLocation = ref({
  country: null,
  state: null,
  city: null,
  neighborhood: null
});

const onClientCountrySelect = (country) => {
  clientLocation.value.country = country;
};

const onClientStateSelect = (state) => {
  clientLocation.value.state = state;
};

const onClientCitySelect = (city) => {
  clientLocation.value.city = city;
};

const onClientNeighborhoodSelect = (neighborhood) => {
  clientLocation.value.neighborhood = neighborhood;
};

const toast = useToast();


const onFormSubmit = async (formValues) => {
  try {
    // Validate that client city is selected (only required for Argentina users)
    const isArgentinaUser = clientLocation.value.country && 
                           (clientLocation.value.country.id === 7 || clientLocation.value.country.country_name === 'Argentina');
    
    if (isArgentinaUser && !clientLocation.value.city) {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Por favor seleccione la ciudad donde vive el cliente.',
        life: 3000,
      });
      return;
    }

    const saleResponse = await api.createPlanSale({
      ...formValues,
      starting_at: formValues.startDate ? formValues.startDate.toISOString() : null,
      // Carry the chosen barrio INTO the destination object — the backend reads
      // destination.neighborhood_id. Without this merge the selected neighborhood is dropped
      // and the plan is saved city-wide.
      destination: {
        ...formValues.destination,
        neighborhood_id: formValues.destination_neighborhood?.id ?? null,
      },
      clientAddress: {
        state_id: clientLocation.value.state?.id,
        city_id: clientLocation.value.city?.id,
        neighborhood_id: clientLocation.value.neighborhood?.id,
      }
    });

    // Free sale: show success and stay on page (no payment required)
    if (saleResponse.data?.success && !saleResponse.data?.payment_url) {
      toast.add({
        severity: 'success',
        summary: 'Éxito',
        detail: 'Invitación de plan enviada correctamente.',
        life: 5000,
      });
      return;
    }

    // Paid sale: redirect to MercadoPago
    const paymentUrl = saleResponse.data?.payment_url;
    if (paymentUrl) {
      toast.add({
        severity: 'success',
        summary: 'Éxito',
        detail: 'Redirigiendo a MercadoPago para completar el pago.',
        life: 3000,
      });

      window.location.href = paymentUrl;
    } else {
      toast.add({
        severity: 'warn',
        summary: 'Atención',
        detail: 'No se pudo generar la preferencia de pago.',
        life: 3000,
      });
    }
  } catch (err) {
    if (err.response?.status === 422 && err.response?.data?.message === 'The email already exists in the database.') {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'El email ya existe en la base de datos.',
        life: 3000,
      });
    } else {
      toast.add({
        severity: 'error',
        summary: 'Error',
        detail: 'Error al crear la venta. Por favor, inténtelo de nuevo.',
        life: 3000,
      });
    }
  }
};
</script>
