<template>
  <AccordionCard icon="pi-file" title="Convenios">
    <div class="card-body">
      <div v-if="!agreements.length" class="empty-state">
        <i class="pi pi-inbox"></i>
        <p>No hay convenios registrados aún</p>
      </div>

      <div v-else class="agreements-table">
        <div class="agreements-header">
          <div class="header-cell">Hospedaje</div>
          <div class="header-cell">Email</div>
        </div>

        <div
          v-for="agreement in agreements"
          :key="agreement.id"
          class="agreements-row"
        >
          <div class="row-cell">{{ agreement.business?.name || 'Sin nombre' }}</div>
          <div class="row-cell email">{{ agreement.host_user_email }}</div>
        </div>
      </div>
    </div>
  </AccordionCard>
</template>

<script setup>
import { computed } from 'vue'
import { useAgreementStore } from '@/js/stores/agreement'
import AccordionCard from '@/js/components/common/AccordionCard.vue'

const agreementStore = useAgreementStore()
const agreements = computed(() => agreementStore.agreements.filter(a => a.accepted))
</script>

<style lang="scss" scoped>
.card-body {
  padding: 0;
}

.empty-state {
  text-align: center;
  padding: 3rem 2rem;
  margin: 2rem;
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
  padding: 2rem;

  .agreements-header {
    display: grid;
    grid-template-columns: 2fr 3fr;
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
    grid-template-columns: 2fr 3fr;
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

      &.email {
        color: #495057;
        font-size: 0.9rem;
      }
    }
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
    }
  }
}
</style>
