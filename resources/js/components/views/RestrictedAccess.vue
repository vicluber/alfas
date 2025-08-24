<template>
  <div class="restricted-access-container">
    <div class="error-background">
      <div class="error-content">
        <div class="error-card">
          <div class="error-header">
            <div class="error-icon">
              <i class="pi pi-lock"></i>
            </div>
            <div class="error-code">403</div>
            <h1 class="error-title">Acceso Restringido</h1>
            <p class="error-subtitle">
              No tienes los permisos necesarios para acceder a esta página
            </p>
          </div>
          
          <div class="error-body">
            <div class="error-illustration">
              <div class="security-elements">
                <div class="shield-element">
                  <i class="pi pi-shield"></i>
                </div>
                <div class="key-element key-1">
                  <i class="pi pi-key"></i>
                </div>
                <div class="key-element key-2">
                  <i class="pi pi-key"></i>
                </div>
                <div class="warning-element">
                  <i class="pi pi-exclamation-triangle"></i>
                </div>
              </div>
            </div>
            
            <!-- <div class="access-info">
              <h3 class="info-title">Información de Acceso</h3>
              <div class="info-grid">
                <div class="info-item">
                  <i class="pi pi-user"></i>
                  <div class="info-content">
                    <span class="info-label">Permiso requerido</span>
                    <span class="info-value">Rol de usuario autorizado</span>
                  </div>
                </div>
                <div class="info-item">
                  <i class="pi pi-shield"></i>
                  <div class="info-content">
                    <span class="info-label">Estado de seguridad</span>
                    <span class="info-value">Acceso denegado</span>
                  </div>
                </div>
                <div class="info-item">
                  <i class="pi pi-info-circle"></i>
                  <div class="info-content">
                    <span class="info-label">Acción sugerida</span>
                    <span class="info-value">Contactar administrador</span>
                  </div>
                </div>
              </div>
            </div> -->
            
            <!-- <div class="help-section">
              <h3 class="help-title">¿Necesitas acceso?</h3>
              <div class="help-grid">
                <div class="help-item">
                  <i class="pi pi-user-plus"></i>
                  <span>Solicitar permisos</span>
                </div>
                <div class="help-item">
                  <i class="pi pi-sign-in"></i>
                  <span>Iniciar con otra cuenta</span>
                </div>
                <div class="help-item">
                  <i class="pi pi-headphones"></i>
                  <span>Contactar soporte</span>
                </div>
              </div>
            </div>
            
            <div class="error-actions">
              <router-link to="/" class="primary-btn">
                <i class="pi pi-home"></i>
                <span>Ir al Inicio</span>
              </router-link>
              <router-link to="/login" class="secondary-btn">
                <i class="pi pi-sign-in"></i>
                <span>Iniciar Sesión</span>
              </router-link>
              <button @click="goBack" class="tertiary-btn">
                <i class="pi pi-arrow-left"></i>
                <span>Volver Atrás</span>
              </button>
            </div> -->
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'RestrictedAccess',
  methods: {
    goBack() {
      if (window.history.length > 1) {
        this.$router.go(-1)
      } else {
        this.$router.push('/')
      }
    }
  }
}
</script>

<style scoped>
/* Main Container */
.restricted-access-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
}

.error-background {
  min-height: 100vh;
  width: 100%;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem;
  position: relative;
  overflow: hidden;
}

.error-background::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="403-pattern" width="25" height="25" patternUnits="userSpaceOnUse"><rect x="0" y="0" width="3" height="3" fill="rgba(255,255,255,0.1)"/><rect x="10" y="10" width="2" height="2" fill="rgba(255,255,255,0.05)"/><rect x="20" y="5" width="2" height="2" fill="rgba(255,255,255,0.08)"/></pattern></defs><rect width="100" height="100" fill="url(%23403-pattern)"/></svg>');
  opacity: 0.3;
}

.error-content {
  max-width: 700px;
  width: 100%;
  position: relative;
  z-index: 1;
}

/* Error Card */
.error-card {
  background: white;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 80px rgba(0, 0, 0, 0.15);
  animation: fadeInUp 0.8s ease-out;
}

.error-header {
  background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
  color: white;
  text-align: center;
  padding: 2rem 2rem 1.5rem;
  position: relative;
  overflow: hidden;
}

.error-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="security-lines" width="15" height="15" patternUnits="userSpaceOnUse"><circle cx="7.5" cy="7.5" r="1" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23security-lines)"/></svg>');
  opacity: 0.3;
}

.error-icon {
  font-size: 3rem;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
  animation: lockShake 2s infinite;
}

.error-code {
  font-size: 4rem;
  font-weight: 900;
  margin-bottom: 1rem;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  position: relative;
  z-index: 1;
}

.error-title {
  font-size: 2rem;
  font-weight: 700;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
}

.error-subtitle {
  font-size: 1.1rem;
  opacity: 0.9;
  margin: 0;
  line-height: 1.6;
  position: relative;
  z-index: 1;
}

/* Error Body */
.error-body {
  padding: 2rem 2rem;
}

/* Security Illustration */
.error-illustration {
  position: relative;
  height: 150px;
  margin-bottom: 3rem;
}

.security-elements {
  position: relative;
  height: 100%;
}

.shield-element {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border-radius: 50% 50% 50% 50% / 60% 60% 40% 40%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 2rem;
  color: white;
  animation: pulse 2s infinite;
  box-shadow: 0 10px 30px rgba(50, 145, 161, 0.3);
}

.key-element {
  position: absolute;
  width: 50px;
  height: 50px;
  background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.2rem;
  color: white;
  animation: rotate 4s linear infinite;
}

.key-1 {
  top: 20px;
  left: 20%;
  animation-direction: normal;
}

.key-2 {
  bottom: 20px;
  right: 20%;
  animation-direction: reverse;
}

.warning-element {
  position: absolute;
  top: 10px;
  right: 20%;
  width: 40px;
  height: 40px;
  background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1rem;
  color: white;
  animation: blink 1.5s infinite;
}

/* Access Info */
.access-info {
  margin-bottom: 3rem;
}

.info-title {
  text-align: center;
  color: #2c3e50;
  font-size: 1.5rem;
  font-weight: 600;
  margin-bottom: 2rem;
}

.info-grid {
  display: grid;
  grid-template-columns: 1fr;
  gap: 1rem;
}

.info-item {
  display: flex;
  align-items: center;
  background: #f8f9fa;
  border-radius: 12px;
  padding: 1rem 1.5rem;
  border-left: 4px solid #3291a1;
  transition: all 0.3s ease;
}

.info-item:hover {
  background: #e9ecef;
  transform: translateX(5px);
}

.info-item i {
  font-size: 1.5rem;
  color: #3291a1;
  margin-right: 1rem;
  flex-shrink: 0;
}

.info-content {
  display: flex;
  flex-direction: column;
}

.info-label {
  font-size: 0.8rem;
  color: #6c757d;
  font-weight: 500;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.info-value {
  font-size: 1rem;
  color: #2c3e50;
  font-weight: 600;
}

/* Help Section */
.help-section {
  margin-bottom: 3rem;
}

.help-title {
  text-align: center;
  color: #2c3e50;
  font-size: 1.3rem;
  font-weight: 600;
  margin-bottom: 1.5rem;
}

.help-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 1rem;
}

.help-item {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 1.5rem 1rem;
  text-align: center;
  transition: all 0.3s ease;
  border: 2px solid transparent;
  cursor: pointer;
}

.help-item:hover {
  background: #e9ecef;
  border-color: #f59e0b;
  transform: translateY(-3px);
}

.help-item i {
  font-size: 1.8rem;
  color: #f59e0b;
  margin-bottom: 0.75rem;
  display: block;
}

.help-item span {
  color: #495057;
  font-weight: 500;
  font-size: 0.9rem;
}

/* Actions */
.error-actions {
  display: flex;
  gap: 1rem;
  justify-content: center;
  flex-wrap: wrap;
}

.primary-btn, .secondary-btn, .tertiary-btn {
  padding: 1rem 1.5rem;
  border-radius: 12px;
  font-size: 1rem;
  font-weight: 600;
  text-decoration: none;
  transition: all 0.3s ease;
  display: inline-flex;
  align-items: center;
  gap: 0.75rem;
  border: none;
  cursor: pointer;
}

.primary-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  color: white;
  box-shadow: 0 8px 25px rgba(50, 145, 161, 0.3);
}

.primary-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 12px 35px rgba(50, 145, 161, 0.4);
  background: linear-gradient(135deg, #2c7d8c 0%, #267078 100%);
  color: white;
  text-decoration: none;
}

.secondary-btn {
  background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
  color: white;
  box-shadow: 0 8px 25px rgba(245, 158, 11, 0.3);
}

.secondary-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 12px 35px rgba(245, 158, 11, 0.4);
  background: linear-gradient(135deg, #d97706 0%, #b45309 100%);
  color: white;
  text-decoration: none;
}

.tertiary-btn {
  background: #f8f9fa;
  color: #495057;
  border: 2px solid #dee2e6;
}

.tertiary-btn:hover {
  background: #e9ecef;
  border-color: #3291a1;
  color: #3291a1;
  transform: translateY(-2px);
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

@keyframes lockShake {
  0%, 50%, 100% {
    transform: rotate(0deg);
  }
  10%, 30% {
    transform: rotate(-3deg);
  }
  20%, 40% {
    transform: rotate(3deg);
  }
}

@keyframes pulse {
  0%, 100% {
    transform: translate(-50%, -50%) scale(1);
  }
  50% {
    transform: translate(-50%, -50%) scale(1.1);
  }
}

@keyframes rotate {
  from {
    transform: rotate(0deg);
  }
  to {
    transform: rotate(360deg);
  }
}

@keyframes blink {
  0%, 50%, 100% {
    opacity: 1;
  }
  25%, 75% {
    opacity: 0.5;
  }
}

/* Mobile Responsive */
@media (max-width: 768px) {
  .error-background {
    padding: 1rem;
  }
  
  .error-header {
    padding: 2rem 1.5rem 1.5rem;
  }
  
  .error-code {
    font-size: 3rem;
  }
  
  .error-title {
    font-size: 1.5rem;
  }
  
  .error-body {
    padding: 2rem 1.5rem;
  }
  
  .help-grid {
    grid-template-columns: 1fr;
    gap: 1rem;
  }
  
  .error-actions {
    flex-direction: column;
  }
  
  .error-illustration {
    height: 120px;
    margin-bottom: 2rem;
  }
  
  .shield-element {
    width: 60px;
    height: 60px;
    font-size: 1.5rem;
  }
  
  .key-element {
    width: 40px;
    height: 40px;
    font-size: 1rem;
  }
  
  .warning-element {
    width: 35px;
    height: 35px;
    font-size: 0.9rem;
  }
}
</style>