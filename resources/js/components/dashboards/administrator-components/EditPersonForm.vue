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
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">ID</label>
        </FloatLabel>
        <Message v-if="$form.id?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.id.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="firstName" :initialValue="person.first_name" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <InputText 
            name="firstName" 
            inputId="inLabel" 
            class="w-100"
          />
          <label for="inLabel">Nombre</label>
        </FloatLabel>
        <Message v-if="$form.firstName?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.firstName.error?.message }}</Message>
      </FormField>

      <FormField v-slot="$field" name="lastName" :initialValue="person.last_name" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <InputText 
            name="lastName" 
            inputId="inLabel"
            class="w-100"
          />
          <label for="inLabel">Apellido</label>
        </FloatLabel>
        <Message v-if="$form.lastName?.invalid" class="mt-3"severity="error" size="small" variant="simple">{{ $form.lastName.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="createAt" :initialValue="person.created_at" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="createAt" 
            inputId="inLabel" 
            class="w-100"
            :disabled="true"
          />
          <label for="inLabel">Fecha de creacion</label>
        </FloatLabel>
        <Message v-if="$form.createAt?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.createAt.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="taxNumber" :initialValue="person.tax_number" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="taxNumber" 
            inputId="inLabel" 
            :min="0"
            class="w-100"
          />
          <label for="inLabel">CUIL</label>
        </FloatLabel>
        <Message v-if="$form.taxNumber?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.taxNumber.error?.message }}</Message>
      </FormField>
    </div>


    <div class="row">
      <FormField v-slot="$field" name="address" :initialValue="person.address" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText  
            name="address" 
            inputId="inLabel" 
            class="w-100"
          />
          <label for="inLabel">Direccion</label>
        </FloatLabel>
        <Message v-if="$form.address?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.address.error?.message }}</Message>
      </FormField>
    </div>

    <div v-if="person?.user">
      <hr>
      <h5 class="mb-3">Informacion de Usuario</h5>
      <div v-if="person?.user">
        <div class="row">
          <FormField v-slot="$field" name="userId" :initialValue="person?.user?.id" class="col-12 mb-3">
            <FloatLabel variant="in">
              <InputText  
                name="userId" 
                inputId="inLabel" 
                class="w-100"
                :disabled="true"
              />
              <label for="inLabel">ID Usuario</label>
            </FloatLabel>
            <Message v-if="$form.userId?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.userId.error?.message }}</Message>
          </FormField>
        </div>

        <div class="row">
          <FormField v-slot="$field" name="email" :initialValue="person?.user?.email" class="col-12 mb-3">
            <FloatLabel variant="in">
              <InputText  
                name="email" 
                inputId="inLabel" 
                class="w-100"
              />
              <label for="inLabel">Email</label>
            </FloatLabel>
            <Message v-if="$form.email?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.email.error?.message }}</Message>
          </FormField>
        </div>

        <div class="row">
          <FormField v-slot="$field" name="role" :initialValue="person?.user?.role" class="col-12 mb-3">
            <FloatLabel variant="in">
              <Select 
                name="roleSelect" 
                v-model="person.user.role"
                :options="roles"
                optionLabel="label"
                optionValue="value"                  
                placeholder="Seleccionar un rol"
                fluid
              />

              <label for="roleSelect">Rol</label>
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

import { roles } from '@/js/enums/roles.js';

const {person} = defineProps({
  person: { type: Object, required: true }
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