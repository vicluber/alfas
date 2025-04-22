<template>
  <div>
    <h5>Datos del Cliente</h5>
    <div class="row">
      <FormField v-slot="$field" name="firstName" initialValue="" class="col-12 col-md-6 mb-3">
      <FloatLabel variant="in">
        <InputText v-bind="$field" inputId="firstName" class="w-100" />
        <label for="firstName">Nombre</label>
      </FloatLabel>
      <Message v-if="$field.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ $field.error?.message }}
      </Message>

    </FormField>
      <FormField v-slot="$field" name="lastName" initialValue="" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <InputText 
            v-bind="$field" 
            inputId="lastName" 
            class="w-100" 
          />
          <label for="lastName">Apellido</label>
        </FloatLabel>
        <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>
    </div>
    
    <div class="row">
      <FormField v-slot="$field" name="taxNumber" initialValue="" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText 
            v-bind="$field" 
            type="number"
            inputId="taxNumber" 
            class="w-100" 
            :mode="'decimal'"
            :useGrouping="false"
          />
          <label for="taxNumber">CUIL</label>
        </FloatLabel>
        <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>
    </div>
    
    <div class="row">
      <FormField v-slot="$field" name="email" initialValue="" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText 
            v-bind="$field" 
            inputId="email" 
            class="w-100"
          />
          <label for="email">Email</label>
        </FloatLabel>

        <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="address" initialValue="" class="col-12 col-md-7 mb-3">
        <FloatLabel variant="in">
          <InputText 
            v-bind="$field" 
            inputId="address"
            class="w-100" 
          />
          <label for="address">Direccion</label>
        </FloatLabel>

        <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>

      <FormField v-slot="$field" name="postalCode" initialValue="" class="col-12 col-md-5 mb-3">
        <FloatLabel variant="in">
          <InputNumber 
            type="number"
            :mode="'decimal'"
            :useGrouping="false"
            v-bind="$field" 
            inputId="postalCode" 
            :min="0"
            :max="100000"
            class="w-100"
          />
          <label for="postalCode">Codidgo postal</label>
        </FloatLabel>

        <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>
    </div>

  </div>
</template>

<script setup>
import { FormField } from '@primevue/forms';
import { FloatLabel, InputNumber, InputText, Message } from 'primevue';

</script>