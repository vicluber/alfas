<template>
  <div>
    <div class="container-fluid">
      <div class="row justify-content-center mb-3">
        <div class="col-12">
          <AgenciesSearch :agencies="agencies" @select="viewDetails" class="agencies-search" />
        </div>
      </div>
      <div class="row">
        <div class="col-12">
            <DataTable :value="agencies" paginator :rows="5" :rowsPerPageOptions="[5, 10, 20]" tableStyle="min-width: 50rem">
              <Column field="id" header="ID"></Column>
              <Column field="name" header="Nombre"></Column>
              <Column field="created_at" header="Fecha Creacion">
                <template #body="{ data }">
                  {{ new Date(data.created_at).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: '2-digit' }) }}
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

    <Dialog v-model:visible="visibleDetails" header="Detalles Agencia" :draggable="false" :modal="true" :style="{ width: '30rem' }">
      <p><strong>ID:</strong> {{ selectedAgency?.id }}</p>
      <p><strong>Nombre:</strong> {{ selectedAgency?.name }}</p>
      <p><strong>Creada:</strong> {{ new Date(selectedAgency?.created_at).toLocaleDateString('es-AR') }}</p>
    </Dialog>
  </div>

  <div class="container-fluid mt-5">
    <h5 class="mb-3">Crear nueva agencia</h5>
    <BaseForm @submit="onFormSubmit" autocomplete="off">
      <div class="row">
        <TextField name="name" label="Nombre" className="col-12" />
      </div>
      <div class="row">
        <EmailField name="companyEmail" label="Email" className="col-12" />
      </div>
      <div class="row">
        <FormField v-slot="ownerField" name="owner_id" class="col-12 mb-3">
          <FloatLabel variant="in">
            <AutoComplete
              v-bind="ownerField"
              :suggestions="filteredOwners"
              @complete="searchOwner"
              :optionLabel="option => `${option.last_name} ${option.first_name}`"
              class="w-100"
              inputId="owner_in_label"
              :forceSelection="true"
              dropdown
            />
            <label for="owner_in_label">Propietario</label>
          </FloatLabel>
          <Message v-if="ownerField?.invalid" class="mt-3" severity="error" size="small" variant="simple">
            {{ ownerField?.error?.message }}
          </Message>
        </FormField>
      </div>

      <Location />

      <div class="row">
        <Button type="submit" label="Crear" class="mt-4 col-12" />
      </div>
    </BaseForm>
  </div>
</template>

<script setup>
import { Button, Column, DataTable, Dialog, AutoComplete, FloatLabel, Message } from 'primevue';
import { FormField } from '@primevue/forms';
import { onMounted, ref } from 'vue';
import { useToast } from 'primevue/usetoast';
import api from '../../../services/api';
import AgenciesSearch from './AgenciesSearch.vue';
import BaseForm from '@/js/components/common/BaseForm.vue';
import { TextField, EmailField, Location } from '@/js/components/common/form-fields';

const toast = useToast();

const agencies = ref(null);
const people = ref([]);
const filteredOwners = ref([]);

const selectedAgency = ref(null);
const visibleDetails = ref(false);

const viewDetails = (data) => {
  selectedAgency.value = data;
  visibleDetails.value = true;
};

const loadTableData = async () => {
  try {
    const response = await api.getAgencies();
    const rawData = response.data.data;

    if (!Array.isArray(rawData)) {
      throw new Error("Formato de respuesta de API inválido");
    }

    agencies.value = rawData;
  } catch (error) {
    console.error("Error cargando datos de tabla:", error);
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

const searchOwner = (event) => {
  const query = event.query?.toLowerCase() ?? '';
  filteredOwners.value = people.value.filter(p =>
    `${p.last_name} ${p.first_name}`.toLowerCase().includes(query)
  );
};


const onFormSubmit = async (values) => {
  const payload = {
    name: values.name,
    address: values.address,
    postal_code: values.postalCode,
    company_email: values.companyEmail,
    owner_id: values.owner_id?.id ?? values.owner_id,
    city_id: values.destiny?.id,
    state_id: values.state?.id,
    neighborhood_id: values.neighborhood?.id,
  };

  try {
    await api.createAgency(payload);
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Agencia creada', life: 3000 });
    await loadTableData();
  } catch (error) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo crear la agencia', life: 3000 });
  }
};

onMounted(() => {
  loadTableData();
  loadPeople();
});


</script>

<style scoped>
.agencies-search {
  padding: 2rem;
}

@media (max-width: 768px) {
  .agencies-search {
    padding: 1rem;
  }
}

@media (max-width: 480px) {
  .agencies-search {
    padding: 0.75rem;
  }
}
</style>