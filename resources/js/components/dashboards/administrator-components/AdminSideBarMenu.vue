<template>
  <div class="p-3 component-main">
    <div class="row">
      <div class="col-12">
        <div>
          <div class="card mb-3">
            <div class="row g-0">
              <div class="col-md-8">
                <div class="card-body">
                  <h5 class="card-title">Cargar Agencia.</h5>
                  <p class="card-text">Estas por crear una nueva agencia para que figure en el sistema, para darles un usuario y para definir su zona.</p>
                  <p class="card-text"><small class="text-muted">Pequeña descripcion o tip</small></p>
                </div>
              </div>
              <div class="col-md-4 d-flex align-items-center justify-content-center">
                <router-link class="nav-link" to="/admin/agencies-table" custom v-slot="{ navigate }">
                  <Button label="Agencia nueva" value="Nueva" severity="secondary" @click="navigate" icon="pi pi-plus"
                    class="w-75" />
                </router-link>
              </div>
              <div class="col-md-8">
                <div class="card-body">
                    <h5 class="card-title">Buscar Agencia</h5>
                    <SearchBar
                      placeholder="Buscar agencia por id o por nombre..."
                      :optionLabel="option => `${option.id} - ${option.name}`"
                      :initialData="agencies"
                      :onItemSelect="onAgencySelect"
                    />
                </div>
              </div>
            </div>
            <div class="row justify-content-center align-items-center my-3"></div>
          </div>

          <div class="card mb-3">
            <div class="row g-0">
              <div class="col-md-8">
                <div class="card-body">
                  <h5 class="card-title">Cargar Persona</h5>
                  <p class="card-text">Crea una nueva persona para registrarla en el sistema.</p>
                  <p class="card-text"><small class="text-muted">Pequeña descripcion o tip</small></p>
                </div>
              </div>
              <div class="col-md-4 d-flex align-items-center justify-content-center">
                <router-link class="nav-link" to="/admin/people-table" custom v-slot="{ navigate }">
                  <Button label="Persona nueva" value="Nueva" severity="secondary" @click="navigate" icon="pi pi-plus" class="w-75" />
                </router-link>
              </div>
              <div class="col-md-8">
                <div class="card-body">
                  <h5 class="card-title">Buscar Persona</h5>
                  <SearchBar
                    placeholder="Buscar persona por id o por nombre..."
                    :optionLabel="option => `${option.id} - ${option.last_name} ${option.first_name}`"
                    :initialData="people"
                    :onItemSelect="onPersonSelect"
                  />
                </div>
              </div>
            </div>
          <div class="row justify-content-center align-items-center my-3"></div>
        </div>

        <div class="card mb-3">
          <div class="row g-0">
            <div class="col-md-8">
              <div class="card-body">
                <h5 class="card-title">Cargar Usuario</h5>
                <p class="card-text">Crear un nuevo usuario asociado a una persona existente.</p>
                <p class="card-text"><small class="text-muted">Pequeña descripcion o tip</small></p>
              </div>
            </div>
            <div class="col-md-4 d-flex align-items-center justify-content-center">
              <router-link class="nav-link" to="/admin/users-table" custom v-slot="{ navigate }">
                <Button label="Usuario nuevo" value="Nuevo" severity="secondary" @click="navigate" icon="pi pi-plus" class="w-75" />
              </router-link>
            </div>
            <div class="col-md-8">
              <div class="card-body">
                <h5 class="card-title">Buscar Usuario</h5>
                <SearchBar
                  placeholder="Buscar usuario por id o por nombre..."
                  :optionLabel="option => `${option.id} - ${option.username}`"
                  :initialData="users"
                  :onItemSelect="onUserSelect"
                />
              </div>
            </div>
          </div>
          <div class="row justify-content-center align-items-center my-3"></div>
        </div>

        <div class="card mb-3">
          <div class="row g-0">
            <div class="col-md-8">
              <div class="card-body">
                <h5 class="card-title">Invitar Usuarios</h5>
                <p class="card-text">Envía invitaciones para agencias o negocios.</p>
                <p class="card-text"><small class="text-muted">Se enviará un enlace de registro por correo</small></p>
              </div>
            </div>
            <div class="col-md-4 d-flex align-items-center justify-content-center">
              <router-link class="nav-link" to="/admin/user-invitations" custom v-slot="{ navigate }">
                <Button label="Invitar" severity="secondary" @click="navigate" icon="pi pi-envelope" class="w-75" />
              </router-link>
            </div>
          </div>
          <div class="row justify-content-center align-items-center my-3"></div>
        </div>
      </div>
    </div>
  </div>
</div>
</template>
<script setup>
import { Button } from 'primevue';
import SearchBar from '../../common/SearchBar.vue';
import { onMounted, computed } from 'vue';
import { useAgencyStore } from '@/js/stores/agency';
import { usePeopleStore } from '@/js/stores/people';
import { useUsersStore } from '@/js/stores/users';

const agencyStore = useAgencyStore();
const peopleStore = usePeopleStore();
const usersStore = useUsersStore();

const agencies = computed(() => agencyStore.agencies);
const people = computed(() => peopleStore.people);
const users = computed(() => usersStore.users);

onMounted(() => {
  agencyStore.loadAgencies();
  peopleStore.loadPeople();
  usersStore.loadUsers();
});

const onAgencySelect = (e) => {
  e.value = null;
};

const onPersonSelect = (e) => {
  e.value = null;
};

const onUserSelect = (e) => {
  e.value = null;
};
</script>
