<template>
  <div>
    <div class="container-fluid">
      <div class="row justify-content-center mb-3">
        <div class="col-12">
          <UsersSearch :users="users" @select="viewDetails" class="users-search" />
        </div>
      </div>
        <div class="row">
          <div class="col-12">
          <DataTable
            :value="users"
            paginator
            :rows="10"
            :rowsPerPageOptions="[10, 20]"
            tableStyle="min-width: 50rem"
            :rowClass="rowClass"
          >
            <Column field="id" header="ID" />
            <Column field="email" header="Email" />
            <Column header="Persona">
              <template #body="{ data }">
                {{ data.person?.last_name }} {{ data.person?.first_name }}
              </template>
            </Column>
            <Column header="Rol">
              <template #body="{ data }">
                <Tag :value="getRoleLabel(data.role)" :severity="getSeverity(data.role)" />
              </template>
            </Column>
            <Column class="w-24 text-end">
              <template #body="{ data }">
                <div class="d-flex justify-content-end gap-3">
                  <Button icon="pi pi-search" @click="viewDetails(data)" severity="secondary" rounded />
                </div>
              </template>
            </Column>
          </DataTable>
        </div>
      </div>
    </div>

    <Dialog v-model:visible="visibleDetails" header="Detalles Usuario" :draggable="false" :modal="true" :style="{ width: '30rem' }">
      <p><strong>ID:</strong> {{ selectedUser?.id }}</p>
      <p><strong>Email:</strong> {{ selectedUser?.email }}</p>
      <p><strong>Rol:</strong> {{ getRoleLabel(selectedUser?.role) }}</p>
      <p><strong>Persona:</strong> {{ selectedUser?.person?.last_name }} {{ selectedUser?.person?.first_name }}</p>
    </Dialog>

    <div class="container-fluid mt-5">
      <h5 class="mb-3">Crear nuevo usuario</h5>
      <BaseForm @submit="onFormSubmit" autocomplete="off" :validation-schema="createUserValidationSchema">
        <div class="row">
          <EmailField name="email" label="Email" className="col-12" />
        </div>
        <div class="row">
          <TextField name="password" label="Contraseña" type="password" className="col-12" />
        </div>
        <div class="row">
          <TextField name="password_confirmation" label="Confirmar Contraseña" type="password" className="col-12" />
        </div>
        <div class="row">
          <SelectField name="role" label="Rol" :options="Object.values(roles)" className="col-12" />
        </div>
        <div class="row">
          <FormField v-slot="personField" name="person_id" class="col-12 mb-3">
            <FloatLabel variant="in">
              <AutoComplete
                v-bind="personField"
                :suggestions="filteredPeople"
                @complete="searchPerson"
                :optionLabel="option => `${option.last_name} ${option.first_name}`"
                class="w-100"
                inputId="person_in_label"
                :forceSelection="true"
                dropdown
              />
              <label for="person_in_label">Persona</label>
            </FloatLabel>
            <Message v-if="personField?.invalid" class="mt-3" severity="error" size="small" variant="simple">
              {{ personField?.error?.message }}
            </Message>
          </FormField>
        </div>
        <div class="row">
          <Button type="submit" label="Crear" class="mt-4 col-12" />
        </div>
      </BaseForm>
    </div>
  </div>
</template>

<script setup>
import { Button, Column, DataTable, Dialog, Tag, AutoComplete, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';
import { onMounted, ref } from 'vue';
import { useToast } from 'primevue/usetoast';
import * as yup from 'yup';
import api from '../../../services/api';
import UsersSearch from './UsersSearch.vue';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { TextField, EmailField, SelectField } from '@/js/components/common/form-fields';
import { roles, getRoleLabel } from '../../../enums/roles';

const toast = useToast();

// Password validation
const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/
const passwordMessage = 'La contraseña debe tener al menos 8 caracteres e incluir mayúsculas, minúsculas, números y símbolos.'

// Local validation schema - ONLY fields in the create user form
const createUserValidationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  password: yup.string().matches(passwordRegex, passwordMessage).required('La contraseña es obligatoria'),
  password_confirmation: yup.string().oneOf([yup.ref('password')], 'Las contraseñas no coinciden').required('Debes confirmar la contraseña'),
  role: yup.string().required('El rol es obligatorio'),
  person_id: yup.mixed().required('Debe seleccionar una persona')
})

const users = ref(null);
const people = ref([]);
const filteredPeople = ref([]);

const selectedUser = ref(null);
const visibleDetails = ref(false);

const viewDetails = (data) => {
  selectedUser.value = data;
  visibleDetails.value = true;
};

const loadTableData = async () => {
  try {
    const response = await api.getUsers();
    const rawData = response.data.data;

    if (Array.isArray(rawData)) {
      users.value = rawData;
    }
  } catch (error) {
    console.error('Error cargando usuarios:', error);
  }
};

const loadPeople = async () => {
  try {
    const response = await api.getPeople();
    const rawData = response.data.data;
    if (Array.isArray(rawData)) {
      people.value = rawData;
    }
  } catch (error) {
    console.error('Error cargando personas:', error);
  }
};

const searchPerson = (event) => {
  const query = event.query?.toLowerCase() ?? '';
  filteredPeople.value = people.value.filter(p =>
    `${p.last_name} ${p.first_name}`.toLowerCase().includes(query)
  );
};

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

const rowClass = (data) => {
  return { 'bg-warning': !data.email_verified_at };
};

const onFormSubmit = async (values) => {
  const payload = {
    email: values.email,
    password: values.password,
    password_confirmation: values.password_confirmation,
    role: values.role?.value ?? values.role,
    person_id: values.person_id?.id ?? values.person_id,
  };
  try {
    await api.createUser(payload);
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Usuario creado', life: 3000 });
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo crear el usuario', life: 3000 });
  }
};

onMounted(() => {
  loadTableData();
  loadPeople();
});
</script>

<style scoped>
.users-search {
  padding: 2rem;
}

@media (max-width: 768px) {
  .users-search {
    padding: 1rem;
  }
}

@media (max-width: 480px) {
  .users-search {
    padding: 0.75rem;
  }
}
</style>
