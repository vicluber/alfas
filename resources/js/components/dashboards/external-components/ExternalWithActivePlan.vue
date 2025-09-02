<template>
  <div class="external-dashboard-active-plan">
    <div class="active-plan-container">
      <div class="active-plan-content">
        <div class="active-plan-icon">
          <i class="pi pi-check-circle"></i>
        </div>
        <h2 class="active-plan-title">Tienes un plan activo</h2>
        <p class="active-plan-message">
          ¡Excelente! Tu plan está activo y puedes acceder a todos los descuentos disponibles.
        </p>
      </div>
    </div>
  </div>
</template>

<style lang="scss" scoped>
.external-dashboard-active-plan {
  min-height: 100vh;
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 25%, #267078 50%, #1f5a64 75%, #1a4d56 100%);
  display: flex;
  align-items: center;
  justify-content: center;
}

.active-plan-container {
  max-width: 500px;
  padding: 3rem 2rem;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 20px;
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  text-align: center;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
}

.active-plan-content {
  color: white;
}

.active-plan-icon {
  font-size: 4rem;
  color: #28a745;
  margin-bottom: 2rem;
  text-shadow: 0 4px 20px rgba(40, 167, 69, 0.5);
}

.active-plan-title {
  font-size: 2.5rem;
  font-weight: 700;
  margin-bottom: 1.5rem;
  text-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
}

.active-plan-message {
  font-size: 1.2rem;
  line-height: 1.6;
  opacity: 0.9;
  margin: 0;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}
</style>