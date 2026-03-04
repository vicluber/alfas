<template>
  <div class="service-card agreements-list">
    <div class="card-header">
      <div class="card-header-content">
        <i class="pi pi-file card-icon"></i>
        <h3 class="card-title">Convenios</h3>
      </div>
    </div>
    <div class="card-body">
      <div v-if="!agreements.length" class="empty-state">
        <i class="pi pi-inbox"></i>
        <p>No hay convenios registrados aún</p>
      </div>

      <div v-else class="agreements-table">
        <div class="agreements-header">
          <div class="header-cell">Hospedaje</div>
          <div class="header-cell">Vigencia</div>
          <div class="header-cell">Estado</div>
          <div class="header-cell">Acciones</div>
        </div>

        <div
          v-for="agreement in agreements"
          :key="agreement.id"
          class="agreements-row"
        >
          <div class="row-cell">{{ agreement.business?.name || 'Sin nombre' }}</div>
          <div class="row-cell dates">
            {{ formatDate(agreement.start_date) }} — {{ formatDate(agreement.end_date) }}
          </div>
          <div class="row-cell">
            <span :class="['status-badge', isActive(agreement) ? 'active' : 'expired']">
              {{ isActive(agreement) ? 'Vigente' : 'Vencido' }}
            </span>
          </div>
          <div class="row-cell actions">
            <router-link
              :to="`/agreement/details/${agreement.id}`"
              custom
              v-slot="{ navigate }"
            >
              <Button
                @click="navigate"
                icon="pi pi-eye"
                class="view-btn"
                size="small"
                v-tooltip="'Ver detalles'"
              />
            </router-link>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { Button } from 'primevue'
import { useAgreementStore } from '@/js/stores/agreement'

const agreementStore = useAgreementStore()
const agreements = computed(() => agreementStore.agreements)

const isActive = (agreement) => new Date(agreement.end_date) >= new Date()

const formatDate = (dateStr) => {
  if (!dateStr) return '—'
  return new Date(dateStr).toLocaleDateString('es-AR', { day: '2-digit', month: '2-digit', year: 'numeric' })
}
</script>

<style lang="scss" scoped>
.service-card {
  background: white;
  border-radius: 20px;
  box-shadow: 0 8px 30px rgba(50, 145, 161, 0.15);
  border: 1px solid rgba(50, 145, 161, 0.1);
  overflow: hidden;
  margin-bottom: 2rem;
}

.card-header {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  padding: 2rem;
  position: relative;
  overflow: hidden;

  &::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0; bottom: 0;
    background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="agreements-pattern" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="10" cy="10" r="1.5" fill="rgba(255,255,255,0.1)"/></pattern></defs><rect width="100" height="100" fill="url(%23agreements-pattern)"/></svg>');
    opacity: 0.3;
  }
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
  color: #ffd700;
}

.card-title {
  font-size: 1.5rem;
  font-weight: 700;
  margin: 0;
  color: white;
}

.card-body {
  padding: 2rem;
}

.empty-state {
  text-align: center;
  padding: 3rem 2rem;
  color: #6c757d;

  i {
    font-size: 3rem;
    margin-bottom: 1.5rem;
    color: #dee2e6;
    display: block;
  }

  p {
    margin: 0;
    font-size: 1.1rem;
  }
}

.agreements-table {
  .agreements-header {
    display: grid;
    grid-template-columns: 2fr 2fr 1fr 80px;
    gap: 1rem;
    padding: 1.25rem 1rem;
    background: #f8f9fa;
    border-radius: 12px;
    margin-bottom: 1rem;

    .header-cell {
      font-weight: 600;
      color: #495057;
      font-size: 0.9rem;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }
  }

  .agreements-row {
    display: grid;
    grid-template-columns: 2fr 2fr 1fr 80px;
    gap: 1rem;
    padding: 1.25rem 1rem;
    background: white;
    border: 1px solid #e9ecef;
    border-radius: 12px;
    margin-bottom: 0.75rem;
    transition: all 0.3s ease;
    align-items: center;

    &:hover {
      background: linear-gradient(135deg, rgba(50, 145, 161, 0.03) 0%, rgba(44, 125, 140, 0.03) 100%);
      border-color: rgba(50, 145, 161, 0.2);
      transform: translateY(-2px);
      box-shadow: 0 4px 12px rgba(50, 145, 161, 0.1);
    }

    .row-cell {
      font-weight: 500;
      color: #2c3e50;
      font-size: 1rem;

      &.dates {
        color: #495057;
        font-size: 0.9rem;
      }

      &.actions {
        display: flex;
        justify-content: center;
      }
    }
  }
}

.status-badge {
  display: inline-block;
  padding: 0.25rem 0.75rem;
  border-radius: 20px;
  font-size: 0.8rem;
  font-weight: 600;

  &.active {
    background: rgba(34, 197, 94, 0.1);
    color: #16a34a;
  }

  &.expired {
    background: rgba(239, 68, 68, 0.1);
    color: #dc2626;
  }
}

.view-btn {
  background: linear-gradient(135deg, #3291a1 0%, #2c7d8c 100%);
  border: none;
  color: white;
  width: 36px;
  height: 36px;
  border-radius: 8px;
  transition: all 0.3s ease;

  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 16px rgba(50, 145, 161, 0.3);
  }
}

@media (max-width: 768px) {
  .agreements-table {
    .agreements-header {
      display: none;
    }

    .agreements-row {
      grid-template-columns: 1fr;
      gap: 0.5rem;
      padding: 1.25rem;

      .row-cell.actions {
        justify-content: flex-start;
      }
    }
  }
}
</style>
