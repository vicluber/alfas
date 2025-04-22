<template>
  <div>
    <h5>Datos del Paquete</h5>

    <div class="row">
      <FormField v-slot="$field" name="city" initialValue="" class="col-md-12 mb-3">
        <FloatLabel variant="in">
          <Select 
            v-model="selectedCity" 
            :options="cities" 
            optionLabel="name" 
            optionValue="id" 
            class="w-100" 
            name="city" 
            inputId="in_label" 
          />
          <label for="in_label">Ciudad</label>
        </FloatLabel>
        <Message v-if="$field?.invalid" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>
    </div>
    
    <div class="row">
      <FormField v-slot="$field" name="startDate" initialValue="" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <DatePicker
            v-bind="$field"
            showIcon
            :minDate="today"   
            inputId="in_label" 
            iconDisplay="input"
            :dateFormat="'dd-mm-yy'"
            class="w-100"
          />
          <label for="in_label">Fecha de inicio</label>
        </FloatLabel>
        <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>

      <FormField v-slot="$field" name="finishDate" initialValue="" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <DatePicker
            v-bind="$field"
            showIcon
            :minDate="today"
            inputId="in_label" 
            iconDisplay="input"
            :dateFormat="'dd-mm-yy'"
            class="w-100"
          />
          <label for="in_label">Fecha final</label>
        </FloatLabel>
        <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
          {{ $field?.error?.message }}
        </Message>
      </FormField>
    </div>

    <!-- <div class="row">
      <FormField v-slot="$field" name="price" initialValue="" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputNumber 
          v-bind="$field" 
          inputId="in_label" 
          mode="currency" 
          currency="ARS" 
          locale="en-AR" 
          :min="0"
          class="w-100"
          />
        <label for="in_label">Precio</label>
      </FloatLabel>

      <Message v-if="$field?.invalid" class="mt-3" severity="error" size="small" variant="simple">
        {{ $field?.error?.message }}
      </Message>
    </FormField>
    </div>

    <div class="row">
      <div class="col-12 mt-0 mb-3">
        <CitiesSelect v-model="selectedCity" />
      </div>
    </div>

    <div class="row">
      <h5 class="col-12 mt-0 mb-3">Datos de factura</h5>
    </div> -->

  </div>
</template>

<script setup>
import { FormField } from '@primevue/forms';
import { DatePicker, FloatLabel, InputText, Message, Select } from 'primevue';

const today = new Date();
</script>