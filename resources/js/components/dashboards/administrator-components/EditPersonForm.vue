<template>
  <BaseForm @submit="onFormSubmit" :initialValues="formInitialValues" className="container">
    <div class="row my-3">
      <h5 class="col-12">Datos del Cliente</h5>
    </div>

    <div class="row">
      <NumberField
        name="person_id"
        label="Person ID"
        className="col-12 mb-3"
        :disabled="true"
      />
    </div>

    <div class="row">
      <FirstNameField className="col-6 mb-3"/>
      <LastNameField className="col-6 mb-3"/>
    </div>
    
    <div class="row">
      <DateField 
        name="created_at" 
        label="Fecha de creacion" 
        :disabled="true"
      />
    </div>

    <div class="row">
      <TaxNumberField className="col-12 mb-3"/>
    </div>

    <div class="row">
      <AddressField className="col-12 mb-3" />
    </div>

    <div v-if="person?.user">
      <hr>
      <h5 class="mb-3">Informacion de Usuario</h5>

      <div class="row">
        <NumberField
          name="user_id"
          label="User ID"
          className="col-12 mb-3"
          :disabled="true"
        />
      </div>

      <div class="row">
        <EmailField
          className="col-12 mb-3"
          :disabled="true"
        />
      </div>

      <div class="row">
        <FormInputField
          name="role"
          label="Seleccionar un rol"
          className="col-12"
        >
          <template #input="{ field, form }">
            <Select 
              name="role" 
              :options="Object.values(roles)"
              optionLabel="label"
              optionValue="value"               
              fluid
            />
          </template>
        </FormInputField>
      </div>

    </div>

    <div class="row">
      <Button type="submit" severity="secondary" label="Editar" class="mt-4 col-12"/>
    </div>

  </BaseForm>
</template>


<script setup>
import { Button, Select } from 'primevue';
import { computed, onMounted } from 'vue';
import { roles } from '@/js/enums/roles';
import { DateField, AddressField, TaxNumberField, NumberField, EmailField, FormInputField, LastNameField, FirstNameField } from '../../common/form-fields';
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
    created_at: person.created_at,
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