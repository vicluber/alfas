<template>
  <Form v-slot="$form" :resolver="yupResolver(resolver)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="w-100">
    <div class="row my-3">
      <h5 class="col-12">Datos del Cliente</h5>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="firstName" initialValue="" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <InputText 
            name="firstName" 
            inputId="in_label" 
            class="w-100"
          />
          <label for="in_label">Nombre</label>
        </FloatLabel>
        <Message v-if="$form.firstName?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.firstName.error?.message }}</Message>
      </FormField>

      <FormField v-slot="$field" name="lastName" initialValue="" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <InputText 
            name="lastName" 
            inputId="in_label"
            class="w-100"
          />
          <label for="in_label">Apellido</label>
        </FloatLabel>
        <Message v-if="$form.lastName?.invalid" class="mt-3"severity="error" size="small" variant="simple">{{ $form.lastName.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="taxNumber" initialValue="" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputText 
            name="taxNumber" 
            inputId="in_label"
            class="w-100"
          />
          <label for="in_label">CUIL</label>
        </FloatLabel>
        <Message v-if="$form.taxNumber?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.taxNumber.error?.message }}</Message>
      </FormField>
    </div>
    <div class="row">
      <FormField v-slot="$field" name="email" initialValue="" class="col-12 mb-3">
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
      <FormField v-slot="$field" name="address" initialValue="" class="col-12 col-md-7 mb-3">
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

      <FormField v-slot="$field" name="postalCode" initialValue="" class="col-12 col-md-5 mb-3">
        <FloatLabel variant="in">
          <InputNumber 
            name="postalCode" 
            inputId="in_label" 
            :min="0"
            :max="100000"
            class="w-100"
          />
          <label for="in_label">Codidgo postal</label>
        </FloatLabel>

        <Message v-if="$form.postalCode?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.postalCode.error?.message }}</Message>
      </FormField>
    </div>

    <hr class="my-4">
    
    <div class="row">
      <h5 class="col-12 mt-0 mb-3">Datos del Paquete</h5>
    </div>
    <div class="row">
      <FormField v-slot="$field" name="city" initialValue="" class="col-12 col-md-6 mb-3">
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
        <Message v-if="$form.startDate?.invalid" severity="error" size="small" variant="simple">{{ $form.startDate.error?.message }}</Message>
      </FormField>
    </div>

    

    <div class="row">
      <FormField v-slot="$field" name="startDate" initialValue="" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <DatePicker
            name="startDate"
            showIcon
            :minDate="today"  
            inputId="in_label" 
            iconDisplay="input"
            :dateFormat="'dd-mm-yy'"
            class="w-100"
          />
          <label for="in_label">Fecha de inicio</label>
        </FloatLabel>
        <Message v-if="$form.startDate?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.startDate.error?.message }}</Message>
      </FormField>

      <FormField v-slot="$field" name="finishDate" initialValue="" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <DatePicker
            name="finishDate"
            showIcon
            :minDate="$form.startDate?.value || today"
            inputId="in_label" 
            iconDisplay="input"
            :dateFormat="'dd-mm-yy'"
            class="w-100"
          />
          <label for="in_label">Fecha final</label>
        </FloatLabel>
        <Message v-if="$form.finishDate?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.finishDate.error?.message }}</Message>
      </FormField>
    </div>

    <div class="row">
      <FormField v-slot="$field" name="price" initialValue="" class="col-12 mb-3">
        <FloatLabel variant="in">
          <InputNumber 
          name="price" 
          inputId="in_label" 
          mode="currency" 
          currency="ARS" 
          locale="en-AR" 
          :min="0"
          class="w-100"
          />
        <label for="in_label">Precio</label>
      </FloatLabel>

      <Message v-if="$form.price?.invalid" class="mt-3" severity="error" size="small" variant="simple">{{ $form.price.error?.message }}</Message>
    </FormField>
    </div>

    <div class="row">
      <div class="col-12 mt-0 mb-3">
        <CitiesSelect v-model="selectedCity" />
      </div>
    </div>

    <div class="row">
      <h5 class="col-12 mt-0 mb-3">Datos de factura</h5>
    </div>

    <div class="row align-items-end align-items-center">
      <!-- Numero de factura input -->
      <FormField v-slot="$field" name="invoiceNumber" initialValue="" class="col-12 col-md-6 mb-3">
        <FloatLabel variant="in">
          <InputText 
            v-bind="$field"
            inputId="in_label_factura"
            class="w-100"
          />
          <label for="in_label_factura">Numero de factura</label>
        </FloatLabel>
        <Message 
          v-if="$form.invoiceNumber?.invalid" 
          class="mt-3" 
          severity="error" 
          size="small" 
          variant="simple"
        >
          {{ $form.invoiceNumber.error?.message }}
        </Message>
      </FormField>

      <!-- Custom File Upload -->
      <div class="col-12 col-md-6 mb-3">
        <div class="row">
          <div class="col-8">
            <input 
              type="file" 
              ref="fileInput" 
              @change="onFileSelected" 
              accept="image/*" 
              class="form-control"
            />
          </div>
          <div class="col-4">
            <button 
              @click="uploadFile" 
              class="btn btn-secondary w-100"
              type="button"
            >
              Upload
            </button>
          </div>
        </div>
      </div>
    </div>
    <div class="row">
      <Button 
        type="submit" 
        severity="secondary" 
        label="Enviar" 
        class="mt-4 col-12"
        :disabled="!fileUploaded"
      />
    </div>
  </Form>
</template>

<script setup>
import { Form, FormField } from '@primevue/forms';
import { Button, DatePicker, FloatLabel, InputNumber, InputText, Message, Select } from 'primevue';
import api from "@/js/services/api";
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { resolver } from '@/js/validations/formValidations';
import { ref } from 'vue';
import CitiesSelect from '@/js/components/common/CitiesSelect.vue'

const toast = useToast();
const fileupload = ref();
import { ref, reactive, onMounted } from 'vue';
import axios from 'axios';

const fileInput = ref(null);
const selectedFile = ref(null);
const fileUploaded = ref(false); // Track if a file has been uploaded
const today = new Date();

// Define formValues as a reactive object
const formValues = reactive({});
const cities = ref([]); // Reactive variable to store cities
const selectedCity = ref(null); // Selected city

// Fetch cities from getCities()
const getCities = async () => {
  try {
    const response = await api.getCities(); // Assuming api.getCities() fetches the cities
    // Map the response to match the expected structure of the Select component
    cities.value = response.data.data.map(city => ({
      name: city.name, // Label for the Select component
      id: city.id     // Value for the Select component
    }));
  } catch (error) {
    console.error('Error fetching cities:', error);
    alert('Failed to load cities.');
  }
};

// Fetch cities when the component is mounted
onMounted(() => {
  getCities();
});
const upload = () => {
  fileupload.value.upload();
};

const selectedCity = ref(null)

const onFileSelected = () => {
  const files = fileInput.value.files;
  if (files && files.length > 0) {
    selectedFile.value = files[0];
    console.log('File selected:', selectedFile.value);
  }
};

const uploadFile = async () => {
  if (!selectedFile.value) {
    alert('Please select a file first.');
    return;
  }

  const formData = new FormData();
  formData.append('file', selectedFile.value);

  try {
    const response = await axios.post('/api/upload', formData, {
      headers: {
        'Content-Type': 'multipart/form-data',
      },
    });

    console.log('Upload successful:', response.data);
    alert('File uploaded successfully!');

    // Save the uploaded file data to formValues
    formValues.file = {
      stored_file_name: response.data.stored_file_name,
      original_file_name: response.data.original_file_name,
      mime_type: selectedFile.value.type, // Add mime_type here
    };

    fileUploaded.value = true; // Mark the file as uploaded
  } catch (error) {
    console.error('Upload failed:', error.response || error);
    alert('File upload failed.');
    fileUploaded.value = false; // Reset the upload status on failure
  }
};

const onFormSubmit = async (form) => {
  console.log('Formulario enviado:', form);
  if (!form.valid) {
    return;
  }

  // Populate formValues with form data
  for (const [key, state] of Object.entries(form.states)) {
    formValues[key] = state.value;
  }

  console.log('Form values with file data:', formValues);

  try {
    const saleResponse = await api.createPlanSale(formValues);
    console.log('Venta creada:', saleResponse);
    alert('Sale created successfully!');
  } catch (err) {
    console.error('Error creating sale:', err.response?.data?.message || err.message);
    alert('Failed to create sale.');
  }
};
</script>

