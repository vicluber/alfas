<template>
  <div class="admin-sidebar-container">
    <div class="admin-background">
      <div class="admin-content">
        
        <!-- Header Section -->
        <div class="admin-header">
          <div class="header-content">
            <div class="header-icon">
              <i class="pi pi-users"></i>
            </div>
            <h1 class="admin-title">Panel de Administración</h1>
            <p class="admin-subtitle">Gestiona usuarios y permisos del sistema</p>
          </div>
        </div>

        <!-- Main Content -->
        <div class="admin-main">
          
          <!-- Agency Invitation Card -->
          <div class="invitation-card">
            <div class="card-header">
              <div class="card-header-content">
                <i class="pi pi-briefcase card-icon"></i>
                <h3 class="card-title">Invitar Usuario de Agencia</h3>
              </div>
            </div>
            <div class="card-body">
              <BaseForm @submit="onInviteAgency">
                <div class="form-group">
                  <EmailField className="modern-field" />
                </div>
                <div class="form-actions">
                  <Button type="submit" label="Enviar Invitación" class="invite-btn" />
                </div>
              </BaseForm>
            </div>
          </div>

          <!-- Business Invitation Card -->
          <div class="invitation-card">
            <div class="card-header">
              <div class="card-header-content">
                <i class="pi pi-shop card-icon"></i>
                <h3 class="card-title">Invitar Usuario de Negocio</h3>
              </div>
            </div>
            <div class="card-body">
              <BaseForm @submit="onInviteBusiness">
                <div class="form-group">
                  <EmailField className="modern-field" />
                </div>
                <div class="form-actions">
                  <Button type="submit" label="Enviar Invitación" class="invite-btn" />
                </div>
              </BaseForm>
            </div>
          </div>

        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField } from '@/js/components/common/form-fields'
import { Button } from 'primevue'
import api from '@/js/services/api'
import { useToast } from 'primevue/usetoast'

const toast = useToast()

const sendInvite = async (email, role) => {
  try {
    await api.sendInvitation({ email, role })
    toast.add({ severity: 'success', summary: 'Éxito', detail: 'Invitación enviada', life: 3000 })
  } catch (err) {
    toast.add({ severity: 'error', summary: 'Error', detail: 'No se pudo enviar la invitación', life: 3000 })
  }
}

const onInviteAgency = async (values) => {
  await sendInvite(values.email, 'agency_user')
}

const onInviteBusiness = async (values) => {
  await sendInvite(values.email, 'business_user')
}
</script>

<style lang="scss" scoped>
/* Main Container */
.admin-sidebar-container {
  min-height: 100vh;
  padding: 2rem;
}

.admin-background {
  min-height: calc(100vh - 4rem);
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  position: relative;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 20px 60px rgba(50, 145, 161, 0.2);
}

.admin-background::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="admin-pattern" width="50" height="50" patternUnits="userSpaceOnUse"><circle cx="25" cy="25" r="2" fill="rgba(255,255,255,0.1)"/><circle cx="10" cy="10" r="1" fill="rgba(255,255,255,0.05)"/><circle cx="40" cy="15" r="1.5" fill="rgba(255,255,255,0.08)"/></pattern></defs><rect width="100" height="100" fill="url(%23admin-pattern)"/></svg>');
  opacity: 0.3;
}

.admin-content {
  position: relative;
  z-index: 1;
  padding: 3rem;
  height: 100%;
}

/* Header Section */
.admin-header {
  text-align: center;
  color: white;
  margin-bottom: 3rem;
  animation: fadeInUp 0.8s ease-out;
}

.header-content {
  max-width: 600px;
  margin: 0 auto;
}

.header-icon {
  font-size: 4rem;
  color: $highlight-primary;
  margin-bottom: 1.5rem;
  text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
  animation: brandPulse 3s ease-in-out infinite;
}

.admin-title {
  font-size: 2.5rem;
  font-weight: 800;
  margin-bottom: 1rem;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  line-height: 1.2;
}

.admin-subtitle {
  font-size: 1.2rem;
  opacity: 0.9;
  line-height: 1.6;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Main Content */
.admin-main {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
  gap: 2rem;
  max-width: 1000px;
  margin: 0 auto;
}

/* Invitation Cards */
.invitation-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.1);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  transition: all 0.4s ease;
  animation: slideInUp 0.8s ease-out;
}

.invitation-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 20px 60px rgba(50, 145, 161, 0.2);
}

.invitation-card:nth-child(2) {
  animation-delay: 0.2s;
}

/* Card Headers */
.card-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  position: relative;
  overflow: hidden;
  padding: 1.5rem 2rem;
}

.card-header::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="card-pattern" width="30" height="30" patternUnits="userSpaceOnUse"><circle cx="15" cy="15" r="1.5" fill="rgba(255,255,255,0.1)"/><circle cx="5" cy="5" r="0.8" fill="rgba(255,255,255,0.05)"/></pattern></defs><rect width="100" height="100" fill="url(%23card-pattern)"/></svg>');
  opacity: 0.3;
}

.card-header-content {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  gap: 1rem;
}

.card-icon {
  font-size: 1.5rem;
  color: $highlight-primary;
  text-shadow: 0 2px 10px rgba($highlight-primary, 0.3);
}

.card-title {
  font-size: 1.3rem;
  font-weight: 700;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* Card Body */
.card-body {
  padding: 2rem;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-actions {
  margin-top: 2rem;
}

/* Button Styling */
:deep(.invite-btn) {
  width: 100%;
  background: linear-gradient(135deg, $highlight-primary 0%, $highlight-secondary 100%);
  border: none;
  border-radius: 12px;
  padding: 1rem 2rem;
  font-weight: 600;
  font-size: 1rem;
  color: white;
  transition: all 0.3s ease;
  box-shadow: 0 6px 20px rgba($highlight-primary, 0.3);
  text-transform: none;
  letter-spacing: 0.5px;
}

:deep(.invite-btn:hover) {
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba($highlight-primary, 0.4);
  background: linear-gradient(135deg, $highlight-secondary 0%, $highlight-primary 100%);
}

:deep(.invite-btn:active) {
  transform: translateY(0);
}

/* Form Field Styling */
:deep(.modern-field) {
  width: 100%;
}

:deep(.modern-field .p-inputtext) {
  width: 100%;
  padding: 1rem 1.25rem;
  border: 2px solid #e5e7eb;
  border-radius: 12px;
  font-size: 1rem;
  background: white;
  transition: all 0.3s ease;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

:deep(.modern-field .p-inputtext:focus) {
  outline: none;
  border-color: $brand-primary;
  box-shadow: 0 0 0 3px rgba($brand-primary, 0.1), 0 4px 12px rgba(0, 0, 0, 0.1);
  transform: translateY(-1px);
}

:deep(.modern-field .p-inputtext:hover) {
  border-color: rgba($brand-primary, 0.5);
}

/* Animations */
@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes slideInUp {
  from {
    opacity: 0;
    transform: translateY(50px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes brandPulse {
  0%, 100% { 
    transform: scale(1); 
    text-shadow: 0 4px 20px rgba($highlight-primary, 0.3);
  }
  50% { 
    transform: scale(1.05); 
    text-shadow: 0 6px 25px rgba($highlight-primary, 0.5);
  }
}

/* Responsive Design */
@media (max-width: 1024px) {
  .admin-main {
    grid-template-columns: 1fr;
    gap: 1.5rem;
  }
  
  .admin-content {
    padding: 2rem;
  }
}

@media (max-width: 768px) {
  .admin-sidebar-container {
    padding: 1rem;
  }
  
  .admin-content {
    padding: 1.5rem;
  }
  
  .admin-title {
    font-size: 2rem;
  }
  
  .admin-subtitle {
    font-size: 1rem;
  }
  
  .header-icon {
    font-size: 3rem;
  }
  
  .card-body {
    padding: 1.5rem;
  }
  
  .card-header {
    padding: 1.25rem 1.5rem;
  }
}

@media (max-width: 480px) {
  .admin-main {
    grid-template-columns: 1fr;
  }
  
  .admin-title {
    font-size: 1.8rem;
  }
  
  .header-icon {
    font-size: 2.5rem;
  }
  
  .card-body {
    padding: 1rem;
  }
}
</style>
