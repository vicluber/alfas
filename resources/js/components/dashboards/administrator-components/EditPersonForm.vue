<template>
  <BaseForm @submit="onFormSubmit" :initialValues="formInitialValues" :validation-schema="personValidationSchema" className="container">

    <div class="row my-3">
      <div class="row">
        <h5 class="col-12">Datos del Cliente</h5>
      </div>
      <div class="row">
        <NumberField name="personId" label="Person ID" className="col-12" :disabled="true"/>
      </div>
      <div class="row">
        <FirstNameField className="col-6"/>
        <LastNameField className="col-6"/>
      </div>
      <div class="row">
        <DateField name="createdAt" label="Fecha de creacion" className='col-12' :disabled="true"/>
      </div>
      <Location />
    </div>

    <div v-if="person?.user">
      <hr>
      <div class="row">
        <h5 class="mb-3">Informacion de Usuario</h5>
      </div>


      <div class="row">
        <EmailField className="col-12" :disabled="true" />
      </div>

      <div class="row">
        <SelectField name="role" label="Seleccionar un rol" :options="Object.values(roles)" className="col-12" />
      </div>
    </div>

    <div class="row">
      <Button type="submit" severity="secondary" label="Editar" class="mt-4 col-12" />
    </div>

  </BaseForm>
</template>


<script setup>
import { Button } from 'primevue';
import { computed } from 'vue';
import * as yup from 'yup';
import { roles } from '@/js/enums/roles';
import { SelectField, DateField, Location, NumberField, EmailField, LastNameField, FirstNameField } from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue';
import api from '@/js/services/api';

const {person} = defineProps({
  person: { type: Object, required: true }
});

const personValidationSchema = yup.object({
  firstName: yup.string().required('El nombre es obligatorio'),
  lastName: yup.string().required('El apellido es obligatorio'),
  country: yup.object().required('El país es obligatorio'),
  state: yup.object().required('La provincia es obligatoria'),
  city: yup.object().required('La ciudad es obligatoria'),
  address: yup.string().required('La dirección es obligatoria'),
  postalCode: yup.string().required('El código postal es obligatorio')
});

const formInitialValues = computed(() => {
  return {
    'personId': person.id,
    firstName: person.first_name,
    lastName: person.last_name,
    createdAt: person.created_at,
    address: person.address,
    postalCode: person.postal_code,
    country: person.country,
    city: person.city,
    state: person.state,
    email: person.user?.email,
    role: person.user?.role,
  };
});

const emit = defineEmits(['saved']);

const onFormSubmit = async (values) => {
  try {
    const payload = {
      first_name: values.firstName,
      last_name: values.lastName,
      address: values.address,
      postal_code: values.postalCode,
      city_id: values.city?.id,
      state_id: values.state?.id,
    };
    
    await api.editPerson(person.id, payload);
    
    if (person.user && values.role !== person.user.role) {
      // Note: Role changes would need a separate user update endpoint
      console.log('Role change requested:', values.role);
    }
    
    emit('saved');
  } catch (error) {
    console.error('Error updating person:', error);
  }
};


</script>