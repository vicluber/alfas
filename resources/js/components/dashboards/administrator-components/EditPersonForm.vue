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
        <TextField name="firstName" label="Nombre" className="col-6"/>
        <TextField name="lastName" label="Apellido" className="col-6"/>
      </div>
      <div class="row">
        <TextField name="mpAlias" label="Alias de MercadoPago" className="col-12"/>
      </div>
      <div class="row">
        <DateField name="createdAt" label="Fecha de creacion" className='col-12' :disabled="true"/>
      </div>
      <LocationDisplay 
        :country="formInitialValues.country"
        :state="formInitialValues.state"
        :city="formInitialValues.city"
        :neighborhood="formInitialValues.neighborhood"
      />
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
import { SelectField, DateField, NumberField, EmailField, TextField } from '@/js/components/common/form-fields';
import LocationDisplay from '@/js/components/common/form-fields/LocationDisplay.vue';
import BaseForm from '@/js/components/common/BaseForm.vue';
import api from '@/js/services/api';

const {person} = defineProps({
  person: { type: Object, required: true }
});

const personValidationSchema = yup.object({
  firstName: yup.string().required('El nombre es obligatorio'),
  lastName: yup.string().required('El apellido es obligatorio'),
  mpAlias: yup.string(),
  role: yup.string()
});

const formInitialValues = computed(() => {
  return {
    'personId': person.id,
    firstName: person.first_name,
    lastName: person.last_name,
    mpAlias: person.mp_alias,
    createdAt: person.created_at,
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
      mp_alias: values.mpAlias,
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