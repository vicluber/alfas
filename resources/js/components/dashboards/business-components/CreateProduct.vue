<template>
  <div class="component-main">
    <div class="create-product-page">
      <div class="page-container">
        
        <div class="page-header">
          <div class="header-icon">
            <i class="pi pi-plus"></i>
          </div>
          <h2 class="page-title">Crear Nuevo Producto</h2>
          <p class="page-subtitle">Completa la información para agregar tu producto</p>
        </div>
        
        <div class="form-container">
          <Form v-slot="$form" :resolver="yupResolver(validationSchema)" :validateOnSubmit="true" @submit="onFormSubmit" ref="formRef" class="product-form">
            
            <div class="form-content">
              
              <div class="form-group">
                <TextField name="nameProduct" label="Nombre del Producto" /> 
              </div>

              <div class="form-group">
                <DescriptionField />
              </div>

              <div class="form-group">
                <CategoriesFieldByModule :alfa-module-id="businessModuleId" />
              </div>

              <div class="form-group form-row">
                <div class="form-col">
                  <PriceField @value-change="(val) => currentPrice = val" />
                </div>
                <div class="form-col">
                  <DiscountPriceField @value-change="(val) => currentDiscount = val" />
                </div>
              </div>

              <!-- Earnings Calculator Display -->
              <div class="form-group">
                <div class="earnings-calculator">
                  <h6 class="calculator-title">
                    <i class="pi pi-calculator"></i>
                    Calculadora de Ganancias
                  </h6>
                  <div class="earnings-grid">
                    <div class="earning-item plan-sale">
                      <span class="earning-label">Cliente con Plan paga:</span>
                      <span class="earning-value">{{ new Intl.NumberFormat('es-AR', { style: 'currency', currency: 'ARS' }).format(calculateEarnings(currentPrice, currentDiscount).planOwnerPrice) }}</span>
                      <span class="earning-note">(Al cliente le sale esto y vos recibís esto menos el 4% como dice a continuación)</span>
                    </div>
                    <div class="earning-item plan-receive">
                      <span class="earning-label">Por la venta de este producto por parte de un cliente con un Plan Alfa, recibís:</span>
                      <span class="earning-value highlight">{{ new Intl.NumberFormat('es-AR', { style: 'currency', currency: 'ARS' }).format(calculateEarnings(currentPrice, currentDiscount).sellerReceivesPlan) }}</span>
                      <span class="earning-note">(tu precio menos el 4% comisión MercadoPago)</span>
                    </div>
                    <div class="earning-item marketplace-receive">
                      <span class="earning-label">Por la venta de este producto por parte de  un cliente sin Plan Alfa (desde el Rincón de descuentos), recibís:</span>
                      <span class="earning-value">{{ new Intl.NumberFormat('es-AR', { style: 'currency', currency: 'ARS' }).format(calculateEarnings(currentPrice, currentDiscount).sellerReceivesMarketplace) }}</span>
                      <span class="earning-note">(tu precio más nuestra comisión menos el 4% de comisión de MercadoPago.)</span>
                    </div>
                  </div>
                </div>
              </div>

              <div class="form-group" v-if="uploadedFileData">
                <div class="image-preview">
                  <h6>Vista previa</h6>
                  <img :src="uploadedFileData.full_url" class="preview-img" alt="Imagen del producto">
                  <p class="file-info">{{ uploadedFileData.original_file_name }} - Imagen subida correctamente</p>
                </div>
              </div>

              <div class="form-group">
                <FileUploadField folder="products" @upload-success="onFileUpload" @file-removed="onFileRemoved"/>
              </div>
              
            </div>
            
            <div class="form-actions">
              <router-link to="/business" custom v-slot="{ navigate }">
                <Button 
                  type="button" 
                  label="Cancelar" 
                  severity="secondary"
                  @click="navigate" 
                  class="cancel-btn"
                />
              </router-link>
              <Button
                type="submit"
                :label="isSubmitting ? 'Creando...' : 'Crear Producto'"
                class="submit-btn"
                :disabled="!uploadedFileData || isSubmitting"
                :loading="isSubmitting"
              />
            </div>
            
          </Form>
        </div>
        
      </div>
    </div>
  </div>
</template>

<script setup>
import api from '@/js/services/api';
import { Form } from '@primevue/forms';
import { Button } from 'primevue';
import { yupResolver } from '@primevue/forms/resolvers/yup';
import { ref, reactive, computed } from 'vue';
import * as yup from 'yup';
import { useToast } from 'primevue/usetoast';
import { useUserStore } from '@/js/stores/user.js'
import { usePeopleStore } from '@/js/stores/people.js'
import { useProductStore } from '@/js/stores/product.js'
import { useBusinessStore } from '@/js/stores/business.js'
import { useRouter, useRoute } from 'vue-router';

import {
  TextField,
  DescriptionField,
  PriceField,
  DiscountPriceField,
  FileUploadField,
  CategoriesFieldByModule
} from '@/js/components/common/form-fields';

const validationSchema = yup.object({
  nameProduct: yup.string().max(100, 'Máximo 100 caracteres').required('El nombre de producto es obligatorio'),
  description: yup.string().max(100, 'Máximo 100 caracteres'),
  price: yup.number().positive().typeError('El precio es obligatorio').required('El precio es obligatorio'),
  priceDiscount: yup.number().min(0).max(100).typeError('El descuento es obligatorio').required('El descuento es obligatorio'),
  categories: yup.array().of(yup.number()).optional()
});

const productStore = useProductStore()
const userStore = useUserStore()
const peopleStore = usePeopleStore()
const businessStore = useBusinessStore()
const toast = useToast()
const formValues = reactive({});
const uploadedFileData = ref(null);
const isSubmitting = ref(false);
const router = useRouter();
const businessModuleId = computed(() => peopleStore.currentPerson?.business?.alfa_module_id || null);
const marketMarkup = computed(() => businessStore.businessAlfaModule?.market_markup || 50);

// Reactive values for earnings calculator
const currentPrice = ref(0);
const currentDiscount = ref(0);

// Helper function to calculate earnings based on price and discount
const calculateEarnings = (price, discount) => {
  const priceVal = price || 0;
  const discountVal = discount || 0;

  const MP_FEE = 0.04; // MercadoPago 4% fee

  // What plan owner pays (full discount applied)
  const planOwnerPrice = priceVal * (1 - discountVal / 100);

  // What seller receives from plan sale (after 4% MP fee)
  const sellerReceivesPlan = planOwnerPrice * (1 - MP_FEE);

  // Marketplace price calculation (reduced discount due to platform markup)
  const platformMarkupValue = parseFloat(marketMarkup.value);
  const marketplaceDiscount = discountVal - (discountVal * platformMarkupValue / 100);
  const marketplacePrice = priceVal * (1 - marketplaceDiscount / 100);

  // What seller receives from marketplace sale
  // Business expects planOwnerPrice, but MP fee is calculated on higher marketplacePrice
  const sellerReceivesMarketplace = planOwnerPrice - (marketplacePrice * MP_FEE);

  return { planOwnerPrice, sellerReceivesPlan, sellerReceivesMarketplace, marketplacePrice };
};

const onFileUpload = (data) => {
  uploadedFileData.value = data;
};

const onFileRemoved = () => {
  uploadedFileData.value = null;
};


const onFormSubmit = async (form) => {
  if (!form.valid || isSubmitting.value) {
    return;
  }

  // Check if file is required and uploaded
  if (!uploadedFileData.value) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'La imagen del producto es obligatoria. Por favor sube una imagen.',
      life: 4000,
    });
    return;
  }

  const keyMap = {
    nameProduct: 'name',
    priceDiscount: 'discount',
  };

  for (const [key, state] of Object.entries(form.states)) {
    const newKey = keyMap[key] || key;
    formValues[newKey] = state.value;
  }
  formValues['business_id'] = peopleStore.businessId
  formValues['file'] = uploadedFileData.value

  isSubmitting.value = true;

  try {
    const response = await api.createProduct(formValues);

    // Add the new product to the store
    if (response.data && response.data.data) {
      productStore.addProduct(response.data.data);
    }

    toast.add({
      severity: 'success',
      summary: 'Éxito',
      detail: '¡Producto creado exitosamente!',
      life: 3000,
    });
    router.push('/business');

  } catch (err) {
    toast.add({
      severity: 'error',
      summary: 'Error',
      detail: 'Error al crear el producto. Por favor, intenta de nuevo.',
      life: 3000,
    });
  } finally {
    isSubmitting.value = false;
  }
};
</script>

<style lang="scss" scoped>
.create-product-page {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  min-height: 100vh;
  padding: 2rem 0;
}

.page-container {
  max-width: 800px;
  margin: 0 auto;
  padding: 0 1rem;
}

.page-header {
  text-align: center;
  margin-bottom: 2rem;
  color: white;
}

.header-icon {
  width: 80px;
  height: 80px;
  margin: 0 auto 1.5rem;
  background: rgba(255, 255, 255, 0.15);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  
  i {
    font-size: 2rem;
    color: white;
  }
}

.page-title {
  font-size: 2.5rem;
  font-weight: 700;
  color: white;
  margin-bottom: 0.5rem;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
}

.page-subtitle {
  color: rgba(255, 255, 255, 0.9);
  font-size: 1.1rem;
  margin: 0;
}

.form-container {
  background: white;
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
}

.form-content {
  padding: 2rem;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-row {
  display: flex;
  gap: 1rem;
  
  @media (max-width: 768px) {
    flex-direction: column;
    gap: 1.5rem;
  }
}

.form-col {
  flex: 1;
}

.form-label {
  display: block;
  font-weight: 600;
  color: #374151;
  margin-bottom: 0.5rem;
  font-size: 0.9rem;
}

.required-asterisk {
  color: #ef4444;
  font-weight: bold;
  margin-left: 2px;
}

.file-info {
  font-size: 0.85rem;
  color: #6b7280;
  margin: 0.5rem 0 0 0;
  font-style: italic;
}

.image-preview {
  text-align: center;
  padding: 1rem;
  background: #f8f9fa;
  border-radius: 8px;
  border: 2px dashed #dee2e6;
  
  h6 {
    margin-bottom: 1rem;
    color: #495057;
  }
}

.preview-img {
  max-width: 200px;
  max-height: 200px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  margin-bottom: 1rem;
}

.view-link {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  color: #3291a1;
  text-decoration: none;
  font-size: 0.9rem;
  
  &:hover {
    color: #267078;
  }
}

.form-actions {
  padding: 1.5rem 2rem 2.5rem;
  background: #f8f9fa;
  border-top: 1px solid #e9ecef;
  display: flex;
  justify-content: flex-end;
  gap: 1rem;
  
  @media (max-width: 480px) {
    flex-direction: column;
  }
}

.submit-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  padding: 0.75rem 2rem;
  border-radius: 8px;
  font-weight: 600;
  transition: all 0.3s ease;
  
  &:hover:not(:disabled) {
    background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(50, 145, 161, 0.3);
  }
  
  &:disabled {
    background: #6c757d !important;
    color: #f8f9fa !important;
    cursor: not-allowed;
    transform: none !important;
    box-shadow: none !important;
    opacity: 0.65;
    position: relative;
    
    &::after {
      content: 'Sube una imagen primero';
      position: absolute;
      bottom: -1.5rem;
      left: 50%;
      transform: translateX(-50%);
      font-size: 0.75rem;
      color: #6c757d;
      white-space: nowrap;
      font-weight: 400;
    }
  }
}

.cancel-btn {
  background: white;
  color: #6c757d;
  border: 1px solid #dee2e6;
  padding: 0.75rem 2rem;
  border-radius: 8px;
  font-weight: 600;
  transition: all 0.3s ease;

  &:hover {
    background: #f8f9fa;
    border-color: #adb5bd;
    color: #495057;
  }
}

.earnings-calculator {
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  border: 1px solid #dee2e6;
  border-radius: 12px;
  padding: 1.25rem;

  .calculator-title {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    color: #495057;
    font-weight: 600;
    margin-bottom: 1rem;
    font-size: 0.95rem;

    i {
      color: #3291a1;
    }
  }

  .earnings-grid {
    display: flex;
    flex-direction: column;
    gap: 0.75rem;
  }

  .earning-item {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    padding: 0.75rem 1rem;
    background: white;
    border-radius: 8px;
    border-left: 3px solid #dee2e6;

    &.plan-sale {
      border-left-color: #6c757d;
    }

    &.plan-receive {
      border-left-color: #ffc107;
      background: linear-gradient(90deg, rgba(40, 167, 69, 0.05) 0%, white 100%);
    }

    &.marketplace-receive {
      border-left-color: #ffc107;
      background: linear-gradient(90deg, rgba(255, 193, 7, 0.05) 0%, white 100%);
    }
  }

  .earning-label {
    font-size: 0.85rem;
    color: #6c757d;
    flex: 1;
    min-width: 150px;
  }

  .earning-value {
    font-weight: 700;
    font-size: 1rem;
    color: #212529;

    &.highlight {
      font-size: 1.1rem;
    }
  }

  .earning-note {
    width: 100%;
    font-size: 0.75rem;
    color: #6c757d;
    margin-top: 0.25rem;
    font-style: italic;
  }
}

@media (max-width: 576px) {
  .earnings-calculator {
    padding: 1rem;

    .earning-item {
      flex-direction: column;
      align-items: flex-start;
      gap: 0.25rem;
    }

    .earning-value {
      font-size: 1.1rem;

      &.highlight {
        font-size: 1.2rem;
      }
    }
  }
}
</style>
