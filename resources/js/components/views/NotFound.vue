<template>
  <div class="not-found-container">
    <div class="error-background">
      <div class="error-content">
        <div class="error-card">
          <div class="error-header">
            <div class="error-icon">
              <i class="pi pi-exclamation-triangle"></i>
            </div>
            <div class="error-code">404</div>
            <h1 class="error-title">Página No Encontrada</h1>
            <p class="error-subtitle">
              Lo sentimos, la página que estás buscando no existe o ha sido movida
            </p>
          </div>
          
          <div class="error-body">
            <div class="error-illustration">
              <div class="floating-elements">
                <div class="element element-1">
                  <i class="pi pi-search"></i>
                </div>
                <div class="element element-2">
                  <i class="pi pi-file"></i>
                </div>
                <div class="element element-3">
                  <i class="pi pi-question-circle"></i>
                </div>
              </div>
            </div>
            
            <div class="error-suggestions">
              <h3 class="suggestions-title">¿Qué puedes hacer?</h3>
              <div class="suggestions-grid">
                <div class="suggestion-item">
                  <i class="pi pi-home"></i>
                  <span>Volver al inicio</span>
                </div>
                <div class="suggestion-item">
                  <i class="pi pi-search"></i>
                  <span>Buscar lo que necesitas</span>
                </div>
                <div class="suggestion-item">
                  <i class="pi pi-refresh"></i>
                  <span>Recargar la página</span>
                </div>
              </div>
            </div>
            
            <div class="error-actions">
              <router-link to="/" class="primary-btn">
                <i class="pi pi-home"></i>
                <span>Ir al Inicio</span>
              </router-link>
              <button @click="goBack" class="secondary-btn">
                <i class="pi pi-arrow-left"></i>
                <span>Volver Atrás</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'NotFound',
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
.not-found-container {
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
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="404-pattern" width="30" height="30" patternUnits="userSpaceOnUse"><circle cx="15" cy="15" r="2" fill="rgba(255,255,255,0.1)"/><circle cx="5" cy="5" r="1" fill="rgba(255,255,255,0.05)"/><circle cx="25" cy="10" r="1.5" fill="rgba(255,255,255,0.08)"/></pattern></defs><rect width="100" height="100" fill="url(%23404-pattern)"/></svg>');
  opacity: 0.3;
}

.error-content {
  max-width: 600px;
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
  background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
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
  background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="error-lines" width="20" height="20" patternUnits="userSpaceOnUse"><path d="M 0 20 L 20 0 M -5 5 L 5 -5 M 15 25 L 25 15" stroke="rgba(255,255,255,0.1)" stroke-width="1"/></pattern></defs><rect width="100" height="100" fill="url(%23error-lines)"/></svg>');
  opacity: 0.3;
}

.error-icon {
  font-size: 3rem;
  margin-bottom: 1rem;
  position: relative;
  z-index: 1;
  animation: bounce 2s infinite;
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

/* Floating Illustration */
.error-illustration {
  position: relative;
  height: 150px;
  margin-bottom: 3rem;
}

.floating-elements {
  position: relative;
  height: 100%;
}

.element {
  position: absolute;
  width: 60px;
  height: 60px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.5rem;
  color: white;
  animation: float 3s ease-in-out infinite;
}

.element-1 {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  top: 20px;
  left: 20%;
  animation-delay: 0s;
}

.element-2 {
  background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
  top: 60px;
  right: 25%;
  animation-delay: 1s;
}

.element-3 {
  background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
  bottom: 20px;
  left: 50%;
  transform: translateX(-50%);
  animation-delay: 2s;
}

/* Suggestions */
.error-suggestions {
  margin-bottom: 3rem;
}

.suggestions-title {
  text-align: center;
  color: #2c3e50;
  font-size: 1.5rem;
  font-weight: 600;
  margin-bottom: 2rem;
}

.suggestions-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 1.5rem;
}

.suggestion-item {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 1.5rem 1rem;
  text-align: center;
  transition: all 0.3s ease;
  border: 2px solid transparent;
}

.suggestion-item:hover {
  background: #e9ecef;
  border-color: #3291a1;
  transform: translateY(-3px);
}

.suggestion-item i {
  font-size: 2rem;
  color: #3291a1;
  margin-bottom: 1rem;
  display: block;
}

.suggestion-item span {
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

.primary-btn, .secondary-btn {
  padding: 1rem 2rem;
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
  background: #f8f9fa;
  color: #495057;
  border: 2px solid #dee2e6;
}

.secondary-btn:hover {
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

@keyframes bounce {
  0%, 20%, 50%, 80%, 100% {
    transform: translateY(0);
  }
  40% {
    transform: translateY(-10px);
  }
  60% {
    transform: translateY(-5px);
  }
}

@keyframes float {
  0%, 100% {
    transform: translateY(0px);
  }
  50% {
    transform: translateY(-20px);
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
  
  .suggestions-grid {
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
  
  .element {
    width: 50px;
    height: 50px;
    font-size: 1.2rem;
  }
}
</style>