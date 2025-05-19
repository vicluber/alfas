<template>
  <BaseForm @submit="onFormSubmit" :initialValues="formInitialValues" className="container">

    <div class="row my-3">
      <div class="row">
        <h5 class="col-12">Datos del Cliente</h5>
      </div>
      <div class="row">
        <NumberField name="personId" label="Person ID" className="col-12 mb-3" :disabled="true"/>
      </div>
      <div class="row">
        <FirstNameField className="col-6 mb-3"/>
        <LastNameField className="col-6 mb-3"/>
      </div>
      <div class="row">
        <DateField name="createdAt" label="Fecha de creacion" className='col-12 mb-3' :disabled="true"/>
      </div>
      <div class="row">
        <TaxNumberField className="col-12 mb-3"/>
      </div>
      <div class="row">
        <AddressField className="col-12 mb-3" />
      </div>
    </div>

    <div v-if="person?.user">
      <hr>
      <div class="row">
        <h5 class="mb-3">Informacion de Usuario</h5>
      </div>

      <div class="row">
        <NumberField name="userId" label="User ID" className="col-12 mb-3" :disabled="true" />
      </div>

      <div class="row">
        <EmailField className="col-12 mb-3" :disabled="true" />
      </div>

      <div class="row">
        <SelectField name="role" label="Seleccionar un rol" :options="Object.values(roles)" className="col-12 mb-3" />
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
import { roles } from '@/js/enums/roles';
import { SelectField, DateField, AddressField, TaxNumberField, NumberField, EmailField, LastNameField, FirstNameField } from '@/js/components/common/form-fields';
import BaseForm from '@/js/components/common/BaseForm.vue'

const {person} = defineProps({
  person: { type: Object, required: true }
});

const formInitialValues = computed(() => {
  return {
    'personId': person.id,
    firstName: person.first_name,
    lastName: person.last_name,
    taxNumber: person.tax_number,
    createdAt: person.created_at,
    address: person.address,
    'userId': person.user?.id,
    email: person.user?.email,
    role: person.user?.role,
  };
});

const onFormSubmit = (form) => {
  console.log('Formulario enviado:', form)
  if(!form.valid){
    return;
  }

  const formValues = {};
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }
  console.log('Valores formulario:', formValues)
  try{
    // const saleResponse = api.createPlanSale(formValues);
    console.log('Venta creada:', saleResponse);
  }
  catch (err){
    console.error(err.respose?.data?.message);
  }
}


</script>