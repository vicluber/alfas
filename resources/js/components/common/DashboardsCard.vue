<template>
  <div class="dashboard-card-container">
    <div class="dashboard-card">
      <div class="card-header">
        <div class="card-icon">
          <i class="pi pi-window-maximize"></i>
        </div>
        <div class="card-header-text">
          <h3 class="card-title">{{ title }}</h3>
          <p class="card-subtitle" v-if="subtitle">{{ subtitle }}</p>
        </div>
      </div>
      
      <div class="card-content">
        <p class="card-description">{{ description }}</p>
      </div>
      
      <div class="card-footer">
        <button class="card-button" @click="visible = true">
          <i class="pi pi-external-link"></i>
          <span>{{ buttonLabel }}</span>
        </button>
      </div>
    </div>

    <!-- Modern Dialog -->
    <Dialog 
      v-model:visible="visible" 
      modal 
      :header="popUpTitle" 
      :draggable="false" 
      class="modern-dashboard-dialog"
      :style="{ width: '90vw', maxWidth: '1000px' }"
    >
      <div class="dialog-content">
        <slot />
      </div>
    </Dialog>
  </div>
</template>

<script setup>
import { Button, Card, Dialog } from 'primevue';
import { ref } from 'vue';

const titleprops = defineProps({
  title: String,
  subtitle: String,
  description: String,
  dialogTitle: String,
  buttonLabel: {
    type: String,
    default: 'Abrir'
  },
  popUpTitle: {
    type: String,
    default: 'Popup'
  }
})

const visible = ref(false);


</script>

<style scoped>
/* Container */
.dashboard-card-container {
  height: 100%;
}

/* Main Card */
.dashboard-card {
  background: white;
  border-radius: 20px;
  padding: 2rem;
  height: 100%;
  display: flex;
  flex-direction: column;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  transition: all 0.4s ease;
  position: relative;
  overflow: hidden;
}

.dashboard-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 4px;
  background: linear-gradient(90deg, #3291a1 0%, #2c7d8c 50%, #267078 100%);
}

.dashboard-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 20px 60px rgba(50, 145, 161, 0.2);
  border-color: rgba(50, 145, 161, 0.3);
}

/* Card Header */
.card-header {
  display: flex;
  align-items: flex-start;
  gap: 1rem;
  margin-bottom: 1.5rem;
}

.card-icon {
  width: 50px;
  height: 50px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 1.25rem;
  box-shadow: 0 6px 20px rgba(50, 145, 161, 0.3);
  flex-shrink: 0;
}

.card-header-text {
  flex: 1;
}

.card-title {
  font-size: 1.3rem;
  font-weight: 700;
  color: #2c3e50;
  margin: 0 0 0.5rem 0;
  line-height: 1.3;
}

.card-subtitle {
  font-size: 0.9rem;
  color: #6c757d;
  margin: 0;
  font-weight: 500;
  opacity: 0.8;
}

/* Card Content */
.card-content {
  flex: 1;
  margin-bottom: 2rem;
}

.card-description {
  color: #495057;
  line-height: 1.6;
  margin: 0;
  font-size: 1rem;
}

/* Card Footer */
.card-footer {
  margin-top: auto;
}

.card-button {
  width: 100%;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border: none;
  border-radius: 12px;
  padding: 1rem 1.5rem;
  font-size: 1rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
  box-shadow: 0 6px 20px rgba(50, 145, 161, 0.3);
}

.card-button:hover {
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba(50, 145, 161, 0.4);
}

.card-button i {
  font-size: 0.9rem;
}

/* Dialog Styling */
:deep(.modern-dashboard-dialog .p-dialog-header) {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  border-radius: 16px 16px 0 0;
  padding: 1.5rem 2rem;
}

:deep(.modern-dashboard-dialog .p-dialog-header .p-dialog-title) {
  font-weight: 700;
  font-size: 1.3rem;
}

:deep(.modern-dashboard-dialog .p-dialog-content) {
  padding: 2rem;
  background: #fafafa;
}

:deep(.modern-dashboard-dialog .p-dialog) {
  border-radius: 16px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
}

.dialog-content {
  background: white;
  border-radius: 12px;
  padding: 1.5rem;
  box-shadow: 0 4px 20px rgba(50, 145, 161, 0.1);
}

/* Responsive Design */
@media (max-width: 768px) {
  .dashboard-card {
    padding: 1.5rem;
  }
  
  .card-header {
    gap: 0.75rem;
    margin-bottom: 1rem;
  }
  
  .card-icon {
    width: 45px;
    height: 45px;
    font-size: 1.1rem;
  }
  
  .card-title {
    font-size: 1.2rem;
  }
  
  .card-subtitle {
    font-size: 0.85rem;
  }
  
  .card-description {
    font-size: 0.95rem;
  }
  
  .card-button {
    padding: 0.875rem 1.25rem;
    font-size: 0.95rem;
  }
  
  :deep(.modern-dashboard-dialog .p-dialog-header) {
    padding: 1.25rem 1.5rem;
  }
  
  :deep(.modern-dashboard-dialog .p-dialog-content) {
    padding: 1.5rem;
  }
  
  .dialog-content {
    padding: 1.25rem;
  }
}

@media (max-width: 480px) {
  .dashboard-card {
    padding: 1.25rem;
  }
  
  .card-title {
    font-size: 1.1rem;
  }
  
  :deep(.modern-dashboard-dialog .p-dialog-header .p-dialog-title) {
    font-size: 1.2rem;
  }
}
</style>