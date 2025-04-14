<template>
  <div class="container-fluid">
    <div class="row justify-content-center mb-3">
      <div class="col-6">
        <PeopleSearch :people="people" @select="viewDetails" />
      </div>
    </div>
    <div class="row">
      <div class="col-12">
        <DataTable :value="people" paginator :rows="10" :rowsPerPageOptions="[10, 20]" tableStyle="min-width: 50rem">
          <Column field="id" header="ID"></Column>
          <Column header="Nombre">
            <template #body="{ data }">
              {{ data.last_name }} {{ data.first_name }}
            </template>
          </Column>

          <Column header="Rol">
            <template #body="{ data }">
                <Tag :value="data.user?.role ?? 'Sin usuario'" :severity="getSeverity(data.user?.role)" />
            </template>
          </Column>

          <Column field="created_at" header="Fecha Creacion">
            <template #body="{ data }">
              {{ new Date(data.created_at).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: '2-digit' }) }}
            </template>
          </Column>

          <Column class="w-24 text-end">
            <template #body="{ data }">
              <div class="d-flex justify-content-end gap-3">
                <Button icon="pi pi-search" @click="viewDetails(data)" severity="secondary" rounded />
                <Button icon="pi pi-pencil" @click="editDetails(data)" severity="success" rounded />
              </div>
            </template>
          </Column>
        </DataTable>
      </div>
    </div>
  </div>

  <Dialog v-model:visible="visibleDetails" header="Informacion personal" :draggable="false" :modal="true" :style="{ width: '30rem' }">
    <p><strong>ID Persona:</strong> {{ selectedPerson?.id }}</p>
    <p><strong>Nombre completo:</strong> {{ selectedPerson?.last_name }} {{ selectedPerson?.first_name }}</p>
    <p><strong>Fecha de creacion:</strong> {{ new Date(selectedPerson?.created_at).toLocaleDateString('es-AR') }}</p>
    <p><strong>CUIL:</strong> {{ selectedPerson?.tax_number }}</p>
    <p><strong>Direccion:</strong> {{ selectedPerson?.address }}</p>

    <div v-if="selectedPerson?.user">
      <hr>
      <h5 class="mb-3">Informacion de Usuario</h5>
      <p><strong>ID Usuario:</strong> {{ selectedPerson?.user?.id }}</p>
      <p><strong>Email:</strong> {{ selectedPerson?.user?.email }}</p>
      <p><strong>Rol:</strong> {{ selectedPerson?.user?.role }}</p>
    </div>
  </Dialog>

  <Dialog v-model:visible="visibleEditDetails" header="Editar Persona" :draggable="false" :modal="true" :style="{ width: '30rem' }">
    <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="container">
      <div class="row my-3">
        <h5 class="col-12">Datos del Cliente</h5>
      </div>

      <div class="row">
        <FormField v-slot="$field" name="id" :initialValue="selectedPerson?.id" class="col-12 mb-3">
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
        <FormField v-slot="$field" name="first_name" :initialValue="selectedPerson?.first_name" class="col-12 col-md-6 mb-3">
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

        <FormField v-slot="$field" name="last_name" :initialValue="selectedPerson?.last_name" class="col-12 col-md-6 mb-3">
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
        <FormField v-slot="$field" name="create_at" :initialValue="selectedPerson?.created_at" class="col-12 mb-3">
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
        <FormField v-slot="$field" name="tax_number" :initialValue="selectedPerson?.tax_number" class="col-12 mb-3">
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
        <FormField v-slot="$field" name="address" :initialValue="selectedPerson?.address" class="col-12 mb-3">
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

      <div v-if="selectedPerson?.user">
        <hr>
        <h5 class="mb-3">Informacion de Usuario</h5>
        <div v-if="selectedPerson?.user">
          <div class="row">
            <FormField v-slot="$field" name="user_id" :initialValue="selectedPerson?.user?.id" class="col-12 mb-3">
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
            <FormField v-slot="$field" name="email" :initialValue="selectedPerson?.user?.email" class="col-12 mb-3">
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
            <FormField v-slot="$field" name="role" :initialValue="selectedPerson?.user?.role" class="col-12 mb-3">
              <FloatLabel variant="in">
                <Select 
                  name="role" 
                  v-model="selectedPerson.user.role"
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
  </Dialog>
  
</template>

<script setup>
import { Form, FormField } from '@primevue/forms';
import { Button, Column, DataTable, Dialog, FloatLabel, InputText, Message, Select, Tag } from 'primevue';
import { onMounted, ref } from 'vue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { resolver } from '@/js/validations/formValidations';
import api from '../../../services/api';
import PeopleSearch from './PeopleSearch.vue';

const people = ref(null)

const selectedPerson = ref(null);
const visibleDetails = ref(false);
const visibleEditDetails = ref(false);

const viewDetails = (data) => {
  selectedPerson.value = data;
  console.log(selectedPerson);
  visibleDetails.value = true;
};
const editDetails = (data) => {
  selectedPerson.value = data;
  console.log(selectedPerson);
  visibleEditDetails.value = true;
};

const roles = [
  { label: 'Admin', value: 'admin' },
  { label: 'User', value: 'user' },
  { label: 'Manager', value: 'manager' },
  { label: 'Guest', value: 'guest' },
];

const getSeverity = (role) => {
  switch (role) {
    case 'admin':
      return 'success';
    case undefined:
    case null:
    case '':
      return 'secondary';
    default:
      return 'info';
  }
};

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

const loadTableData = async () => {
  try {
    const response = await api.getPeople();
    const rawData = response.data.data;

    if (!Array.isArray(rawData)) {
      throw new Error("Invalid API response format");
    }
    people.value = rawData;
  } catch (error) {
    console.error("Error loading table data:", error);
  }
};

onMounted(loadTableData);


</script>