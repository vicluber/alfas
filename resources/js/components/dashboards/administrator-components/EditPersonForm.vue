<template>

  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="container">
    <div class="row my-3">
      <h5 class="col-12">Datos del Cliente</h5>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="id" :initialValue="person.id" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="id" 
            inputId="in_label" 
            class="w-100"
            :disabled="true"
          />
          <label for="in_label">ID</label>
        </FloatLabel>
        <Message v-if="$form.id?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="first_name" :initialValue="person.first_name" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <InputText 
            name="first_name" 
            inputId="in_label" 
            class="w-100"
          />
          <label for="in_label">Nombre</label>
        </FloatLabel>
        <Message v-if="$form.first_name?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.first_name.error?.message }}</Message>
      </FormField>

      <FormField v-slot="$field" name="last_name" :initialValue="person.last_name" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <InputText 
            name="last_name" 
            inputId="in_label"
            class="w-100"
          />
          <label for="in_label">Apellido</label>
        </FloatLabel>
        <Message v-if="$form.last_name?.invalid" class="mt-3"severity="error" size="small" variant="simple">{{ $form.last_name.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="create_at" :initialValue="person.created_at" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="create_at" 
            inputId="in_label" 
            class="w-100"
            :disabled="true"
          />
          <label for="in_label">Fecha de creacion</label>
        </FloatLabel>
        <Message v-if="$form.create_at?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.create_at.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="tax_number" :initialValue="person.tax_number" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="tax_number" 
            inputId="in_label" 
            class="w-100"
          />
          <label for="in_label">CUIL</label>
        </FloatLabel>
        <Message v-if="$form.tax_number?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.tax_number.error?.message }}</Message>
      </FormField>
    </div>


    <div class="row">
      <FormField v-slot="$field" name="address" :initialValue="person.address" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="address" 
            inputId="in_label" 
            class="w-100"
          />
          <label for="in_label">Direccion</label>
        </FloatLabel>
        <Message v-if="$form.address?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.address.error?.message }}</Message>
      </FormField>
    </div>

    <div v-if="person?.user">
      <hr>
      <h5 class="mb-3">Informacion de Usuario</h5>
      <div v-if="person?.user">
        <div class="row">
          <FormField v-slot="$field" name="user_id" :initialValue="person?.user?.id" class="col-12 mb-3">
            <FloatLabel variant="in">
              <InputText  
                name="user_id" 
                inputId="in_label" 
                class="w-100"
                :disabled="true"
              />
              <label for="in_label">ID Usuario</label>
            </FloatLabel>
            <Message v-if="$form.user_id?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.user_id.error?.message }}</Message>
          </FormField>
        </div>

        <div class="row">
          <FormField v-slot="$field" name="email" :initialValue="person?.user?.email" class="col-12 mb-3">
            <FloatLabel variant="in">
              <InputText  
                name="email" 
                inputId="in_label" 
                class="w-100"
              />
              <label for="in_label">Email</label>
            </FloatLabel>
            <Message v-if="$form.email?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.email.error?.message }}</Message>
          </FormField>
        </div>

        <div class="row">
          <FormField v-slot="$field" name="role" :initialValue="person?.user?.role" class="col-12 mb-3">
            <FloatLabel variant="in">
              <Select 
                name="role" 
                v-model="person.user.role"
                :options="roles"
                optionLabel="label"
                optionValue="value"                  
                placeholder="Seleccionar un rol"
                fluid
              />

              <label for="role_select">Rol</label>
            </FloatLabel>

            <Message v-if="$form.role?.invalid" class="mt-3" severity="error" size="small" variant="simple">
              {{ $form.role.error?.message }}
            </Message>
          </FormField>
        </div>
      </div>

    <div class="row">
      <Button type="submit" severity="secondary" label="Editar" class="mt-4 col-12"/>
    </div>
    </div>
  </Form>
</template>


<script setup>

import { Form, FormField } from '@primevue/forms';
import { Button, FloatLabel, Message, Select, InputText } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { resolver } from '@/js/validations/formValidations';

const {person} = defineProps({
  person: { type: Object, required: true }
});

const roles = [
  { label: 'Admin', value: 'admin' },
  { label: 'User', value: 'user' },
  { label: 'Bussiness', value: 'bussiness' },
  { label: 'Agent', value: 'agent' },
];

const onFormSubmit = (form) => {
  console.log('Formulario enviado:', form)
  if(!form.valid){
    return;
  }

  const formValues = {};
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }
  console.log(formValues)
  try{
    // const saleResponse = api.createPlanSale(formValues);
    console.log('Venta creada:', saleResponse);
  }
  catch (err){
    console.error(err.respose?.data?.message);
  }
}


</script>